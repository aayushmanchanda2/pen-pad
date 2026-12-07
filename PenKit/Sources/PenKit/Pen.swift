import Foundation

/// PenGPT's handwriting model in Swift: a port of `Pen.raw`, `Pen.tokens` and `Pen.write`
/// from PenGPT's `inference/pen.py` (Sam Greydanus, Apache-2.0), text path only.
public final class Pen: Sendable {
    public static let directions: [(Int, Int)] = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]
    public static let down = 8
    public static let up = 9
    static let nBase = 10

    struct Layer: Sendable {
        let q, kv, proj, qNorm, kNorm: Matrix
        let crossQ, crossKV, crossProj, crossQNorm, crossKNorm: Matrix
        let fc, fcOut: Matrix
    }

    public let model: PenModel
    public let pad, end, word, bos: Int
    public var writers: [String] { model.writers }
    let C, H, hd, nLayer, n: Int
    let layers: [Layer]
    let tokEmb, ctxEmb, ctxPosEmb, head, writerEmb, penPosProj: Matrix
    let residScale, x0Scale: [Float]
    /// Cumulative path of each token in grid steps, and its total move.
    let paths: [[(Int, Int)]]
    let deltas: [(Int, Int)]
    let cosTable, sinTable: [Float]
    let freq: [Float]

    public convenience init() throws { try self.init(model: .bundled()) }

    public init(model: PenModel) throws {
        self.model = model
        let m = model.meta
        tokEmb = try model.tensor("tok_emb.weight")
        ctxEmb = try model.tensor("ctx_emb.weight")
        ctxPosEmb = try model.tensor("ctx_pos_emb.weight")
        head = try model.tensor("head.weight")
        writerEmb = try model.tensor("writer_emb.weight")
        penPosProj = try model.tensor("pen_pos_proj.weight")
        residScale = try model.tensor("resid_scale").data
        x0Scale = try model.tensor("x0_scale").data
        C = tokEmb.cols
        H = m.n_head
        hd = C / H
        nLayer = m.n_layer
        n = min(m.max_seq_length, m.block_size)
        layers = try (0..<m.n_layer).map { i in
            func t(_ k: String) throws -> Matrix { try model.tensor("blocks.\(i).\(k).weight") }
            return Layer(q: try t("attn.q"), kv: try t("attn.kv"), proj: try t("attn.proj"),
                         qNorm: try t("attn.q_norm"), kNorm: try t("attn.k_norm"),
                         crossQ: try t("cross_attn.q"), crossKV: try t("cross_attn.kv"), crossProj: try t("cross_attn.proj"),
                         crossQNorm: try t("cross_attn.q_norm"), crossKNorm: try t("cross_attn.k_norm"),
                         fc: try t("fc"), fcOut: try t("fc_out"))
        }

        let vocab = Pen.nBase + model.merges.count
        pad = vocab; end = vocab + 1; word = vocab + 2; bos = vocab + 3
        var steps: [[(Int, Int)]] = Pen.directions.map { [$0] } + Array(repeating: [], count: vocab + 4 - 8)
        for (a, b, merged) in model.merges { steps[merged] = steps[a] + steps[b] }
        deltas = steps.map { $0.reduce((0, 0)) { ($0.0 + $1.0, $0.1 + $1.1) } }
        paths = steps.map { s in
            var x = 0, y = 0
            return s.map { x += $0.0; y += $0.1; return (x, y) }
        }

        let half = hd / 2
        var cosT = [Float](repeating: 0, count: m.block_size * half)
        var sinT = cosT
        for t in 0..<m.block_size {
            for j in 0..<half {
                let angle = Float(Double(t) * pow(10_000.0, -(Double(2 * j) / Double(hd))))
                cosT[t * half + j] = cos(angle)
                sinT[t * half + j] = sin(angle)
            }
        }
        cosTable = cosT
        sinTable = sinT
        freq = (0..<m.bands).map { Float(Double.pi / pow(2.0, Double($0 + 1))) }
    }

    public func writerIndex(_ name: String) -> Int? { model.writers.firstIndex(of: name) }

    // MARK: - Sampling

    /// One run of the model. Returns the new tokens after `prefix`, and whether it ended with END.
    public func raw(_ text: String, writer: Int, prefix: [[Int]] = [], temperature: Float = 0, topK: Int? = nil,
                    rng: inout SeededRNG) -> (tokens: [Int], done: Bool) {
        let C = C, H = H, hd = hd, half = hd / 2, n = n, nLayer = nLayer
        let meta = model.meta
        let scale = Float(pow(Double(hd), -0.5))

        // Context: the writer, then the text's UTF-8 bytes.
        var ids = Array(text.utf8.map { Int($0) + 1 }.prefix(meta.max_text_length))
        if meta.text_end { ids.append(257) }
        let Lc = 1 + ids.count
        let ctx = UnsafeMutablePointer<Float>.allocate(capacity: Lc * C)
        defer { ctx.deallocate() }
        writerEmb.data.withUnsafeBufferPointer { rms($0.baseAddress! + writer * C, C, ctx) }
        for (j, id) in ids.enumerated() {
            let row = ctx + (j + 1) * C
            for c in 0..<C { row[c] = ctxEmb.data[id * C + c] + ctxPosEmb.data[j * C + c] }
            rms(row, C, row)
        }
        // Cross-attention keys and values per layer, laid out [layer][head][position][hd].
        let crossK = UnsafeMutablePointer<Float>.allocate(capacity: nLayer * H * Lc * hd)
        let crossV = UnsafeMutablePointer<Float>.allocate(capacity: nLayer * H * Lc * hd)
        defer { crossK.deallocate(); crossV.deallocate() }
        let kvRow = UnsafeMutablePointer<Float>.allocate(capacity: 2 * C)
        defer { kvRow.deallocate() }
        for (i, L) in layers.enumerated() {
            for r in 0..<Lc {
                L.crossKV.apply(ctx + r * C, kvRow)
                for h in 0..<H {
                    let k = crossK + ((i * H + h) * Lc + r) * hd
                    let v = crossV + ((i * H + h) * Lc + r) * hd
                    rms(kvRow + h * hd, hd, k)
                    for d in 0..<hd {
                        k[d] *= L.crossKNorm.data[d]
                        v[d] = kvRow[C + h * hd + d]
                    }
                }
            }
        }

        // Buffers for one step.
        let K = UnsafeMutablePointer<Float>.allocate(capacity: nLayer * H * n * hd)
        let V = UnsafeMutablePointer<Float>.allocate(capacity: nLayer * H * n * hd)
        let x0 = UnsafeMutablePointer<Float>.allocate(capacity: C)
        let x = UnsafeMutablePointer<Float>.allocate(capacity: C)
        let a = UnsafeMutablePointer<Float>.allocate(capacity: C)
        let q = UnsafeMutablePointer<Float>.allocate(capacity: C)
        let kv = UnsafeMutablePointer<Float>.allocate(capacity: 2 * C)
        let att = UnsafeMutablePointer<Float>.allocate(capacity: C)
        let tmp = UnsafeMutablePointer<Float>.allocate(capacity: 4 * C)
        let hidden = UnsafeMutablePointer<Float>.allocate(capacity: 4 * C)
        let scores = UnsafeMutablePointer<Float>.allocate(capacity: max(n, Lc))
        let posIn = UnsafeMutablePointer<Float>.allocate(capacity: 4 * meta.bands)
        let logits = UnsafeMutablePointer<Float>.allocate(capacity: head.rows)
        defer {
            for p in [K, V, x0, x, a, q, kv, att, tmp, hidden, scores, posIn, logits] { p.deallocate() }
        }

        func attend(_ q: UnsafePointer<Float>, _ keys: UnsafePointer<Float>, _ values: UnsafePointer<Float>, _ count: Int,
                    _ out: UnsafeMutablePointer<Float>) {
            var mx = -Float.infinity
            for j in 0..<count {
                scores[j] = dot(keys + j * hd, q, hd) * scale
                mx = max(mx, scores[j])
            }
            var sum: Float = 0
            for j in 0..<count {
                scores[j] = exp(scores[j] - mx)
                sum += scores[j]
            }
            for d in 0..<hd { out[d] = 0 }
            for j in 0..<count {
                let w = scores[j] / sum
                let v = values + j * hd
                for d in 0..<hd { out[d] += w * v[d] }
            }
        }

        func rotate(_ u: UnsafeMutablePointer<Float>, _ t: Int) {
            for j in 0..<half {
                let c = cosTable[t * half + j], s = sinTable[t * half + j]
                let lo = u[j], hi = u[half + j]
                u[j] = lo * c + hi * s
                u[half + j] = hi * c - lo * s
            }
        }

        var seq = [bos] + prefix.flatMap { $0 + [word, word] }
        var penX = 0, penY = 0
        for t in 0..<(n - 1) {
            let tok = seq[t]
            penX += deltas[tok].0
            penY += deltas[tok].1
            let bands = meta.bands
            for (axis, p) in [Float(penX), Float(penY)].enumerated() {
                for b in 0..<bands {
                    let angle = p * freq[b]
                    posIn[axis * 2 * bands + b] = sin(angle)
                    posIn[axis * 2 * bands + bands + b] = cos(angle)
                }
            }
            if bands > 0 {
                penPosProj.apply(posIn, tmp)
                for c in 0..<C { x0[c] = tokEmb.data[tok * C + c] + tmp[c] }
            } else {
                for c in 0..<C { x0[c] = tokEmb.data[tok * C + c] }
            }
            rms(x0, C, x0)
            x.update(from: x0, count: C)

            for (i, L) in layers.enumerated() {
                let rs = residScale[i], xs = x0Scale[i]
                for c in 0..<C { x[c] = rs * x[c] + xs * x0[c] }
                rms(x, C, a)
                L.kv.apply(a, kv)
                L.q.apply(a, q)
                for h in 0..<H {
                    let qh = q + h * hd, kh = kv + h * hd
                    rms(qh, hd, qh)
                    rms(kh, hd, kh)
                    for d in 0..<hd {
                        qh[d] *= L.qNorm.data[d]
                        kh[d] *= L.kNorm.data[d]
                    }
                    rotate(qh, t)
                    rotate(kh, t)
                    let base = ((i * H + h) * n + t) * hd
                    (K + base).update(from: kh, count: hd)
                    (V + base).update(from: kv + C + h * hd, count: hd)
                }
                for h in 0..<H {
                    let base = (i * H + h) * n * hd
                    attend(q + h * hd, K + base, V + base, t + 1, att + h * hd)
                }
                L.proj.apply(att, tmp)
                for c in 0..<C { x[c] += tmp[c] }

                rms(x, C, a)
                L.crossQ.apply(a, q)
                for h in 0..<H {
                    let qh = q + h * hd
                    rms(qh, hd, qh)
                    for d in 0..<hd { qh[d] *= L.crossQNorm.data[d] }
                    let base = (i * H + h) * Lc * hd
                    attend(qh, crossK + base, crossV + base, Lc, att + h * hd)
                }
                L.crossProj.apply(att, tmp)
                for c in 0..<C { x[c] += tmp[c] }

                rms(x, C, a)
                L.fc.apply(a, hidden)
                for j in 0..<L.fc.rows {
                    let r = max(hidden[j], 0)
                    hidden[j] = r * r
                }
                L.fcOut.apply(hidden, tmp)
                for c in 0..<C { x[c] += tmp[c] }
            }
            if t < seq.count - 1 { continue }

            rms(x, C, a)
            head.apply(a, logits)
            let vocab = head.rows
            // 15 tanh(l / 15), then log-softmax, in float32 as pen.py does, so ties break the same way.
            var mx = -Float.infinity
            for j in 0..<vocab {
                logits[j] = 15 * tanh(logits[j] / 15)
                mx = max(mx, logits[j])
            }
            var sum: Float = 0
            for j in 0..<vocab {
                logits[j] -= mx
                sum += exp(logits[j])
            }
            let logSum = log(sum)
            for j in 0..<vocab { logits[j] -= logSum }

            var next = 0
            if temperature > 0 {
                for j in 0..<vocab { logits[j] /= temperature }
                if let k = topK, k > 0, k < vocab {
                    let cut = (0..<vocab).map { logits[$0] }.sorted()[vocab - k]
                    for j in 0..<vocab where logits[j] < cut { logits[j] = -.infinity }
                }
                var top = -Float.infinity
                for j in 0..<vocab { top = max(top, logits[j]) }
                var total: Double = 0
                for j in 0..<vocab { total += Double(exp(logits[j] - top)) }
                var pick = Double.random(in: 0..<1, using: &rng) * total
                next = vocab - 1
                for j in 0..<vocab {
                    pick -= Double(exp(logits[j] - top))
                    if pick < 0 { next = j; break }
                }
            } else {
                var best = -Float.infinity
                for j in 0..<vocab where logits[j] > best {
                    best = logits[j]
                    next = j
                }
            }
            seq.append(next)
            if next == end { break }
        }
        let skip = 1 + prefix.reduce(0) { $0 + $1.count + 2 }
        return (Array(seq[skip...]), seq.last == end)
    }

    /// The finished words of one run, as token lists without WORD separators.
    public func tokens(_ text: String, writer: Int, prefix: [[Int]] = [], temperature: Float = 0, topK: Int? = nil,
                       rng: inout SeededRNG) -> [[Int]] {
        let (new, done) = raw(text, writer: writer, prefix: prefix, temperature: temperature, topK: topK, rng: &rng)
        let body = done ? Array(new.dropLast()) : new
        var words: [[Int]] = [[]]
        for t in body {
            if t == word { words.append([]) } else { words[words.count - 1].append(t) }
        }
        words = words.filter { !$0.isEmpty }
        return done ? words : Array(words.dropLast())
    }

    /// Handwrite `text`, two words at a time with the previous word as context, as pen.py's `write` does.
    /// Returns one token list per whitespace-separated word (empty if the model could not write it).
    public func wordTokens(_ text: String, writer: Int, temperature: Float = 0, topK: Int? = nil, seed: UInt64 = 0,
                           wordsAtATime: Int = 2) -> [[Int]] {
        var rng = SeededRNG(seed: seed)
        let texts = text.split(whereSeparator: \.isWhitespace).map(String.init)
        var out: [[Int]] = []
        var prior: [String] = [], priorTokens: [[Int]] = []
        for i in stride(from: 0, to: texts.count, by: wordsAtATime) {
            let chunk = Array(texts[i..<min(i + wordsAtATime, texts.count)])
            if (prior + chunk).joined(separator: " ").utf8.count > model.meta.max_text_length {
                prior = []; priorTokens = []
            }
            var toks = tokens((prior + chunk).joined(separator: " "), writer: writer, prefix: priorTokens,
                              temperature: temperature, topK: topK, rng: &rng)
            if toks.count < chunk.count {
                for w in chunk[toks.count...] {
                    toks.append(tokens(w, writer: writer, temperature: temperature, topK: topK, rng: &rng).first ?? [])
                }
            }
            let mine = Array(toks.prefix(chunk.count))
            out += mine
            if mine.allSatisfy({ !$0.isEmpty }) {
                prior = Array(chunk.suffix(1)); priorTokens = Array(mine.suffix(1))
            } else {
                prior = []; priorTokens = []
            }
        }
        return out
    }

    /// Handwrite `text` and return each word's ink, in model units (one unit is about a line's height).
    public func write(_ text: String, writer: String = "sam", temperature: Float = 0, topK: Int? = nil, seed: UInt64 = 0) -> [[PenPoint]] {
        let w = writerIndex(writer) ?? 0
        return wordTokens(text, writer: w, temperature: temperature, topK: topK, seed: seed).map(decode)
    }
}

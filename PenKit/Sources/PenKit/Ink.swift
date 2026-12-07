import Foundation

/// One point of ink. `down` is false on the point where the pen lifts.
public struct PenPoint: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var down: Bool

    public init(x: Double, y: Double, down: Bool) {
        self.x = x; self.y = y; self.down = down
    }
}

struct P2 {
    var x, y: Double
    static func - (a: P2, b: P2) -> P2 { P2(x: a.x - b.x, y: a.y - b.y) }
}

/// The ranges of points that are pen-down runs (end exclusive), as pen.py's `strokes`.
public func strokeRanges(_ points: [PenPoint]) -> [Range<Int>] {
    var out: [Range<Int>] = []
    var start: Int?
    for (i, p) in points.enumerated() {
        if p.down, start == nil { start = i }
        if !p.down, let s = start { out.append(s..<i); start = nil }
    }
    if let s = start { out.append(s..<points.count) }
    return out
}

extension Pen {
    /// Turn tokens into ink: follow the moves, scale to model units, smooth, then fit curves.
    public func decode(_ tokens: [Int]) -> [PenPoint] {
        var raw: [(Int, Int, Bool)] = []
        var x = 0, y = 0, isDown = false
        for t in tokens {
            if t == Pen.down {
                isDown = true
                raw.append((x, y, true))
            } else if t == Pen.up {
                if isDown { raw.append((x, y, false)) }
                isDown = false
            } else if t >= 0, t < paths.count, let last = paths[t].last {
                if isDown { for p in paths[t] { raw.append((x + p.0, y + p.1, true)) } }
                x += last.0; y += last.1
            }
        }
        let grid = model.meta.grid
        var out = raw.map { PenPoint(x: Double($0.0) * grid, y: Double($0.1) * grid, down: $0.2) }
        let original = out
        for r in strokeRanges(out) where r.count >= 3 {
            for i in (r.lowerBound + 1)..<(r.upperBound - 1) {
                out[i].x = (original[i - 1].x + original[i].x + original[i + 1].x) / 3
                out[i].y = (original[i - 1].y + original[i].y + original[i + 1].y) / 3
            }
        }
        return curves(out, grid: grid)
    }
}

/// Fit each pen-down run with smooth curves, keeping its point count (pen.py's `curves`).
public func curves(_ points: [PenPoint], grid: Double) -> [PenPoint] {
    var out = points
    for r in strokeRanges(points) {
        let s = points[r].map { P2(x: $0.x, y: $0.y) }
        let c = curve(s, grid: grid)
        for (k, p) in c.enumerated() {
            out[r.lowerBound + k].x = p.x
            out[r.lowerBound + k].y = p.y
        }
    }
    return out
}

func sharp(_ a: P2, _ b: P2) -> Bool {
    a.x * b.x + a.y * b.y <= -0.5 * ((a.x * a.x + a.y * a.y) * (b.x * b.x + b.y * b.y)).squareRoot()
}

func corners(_ s: [P2], tol: Double) -> [Int] {
    var keep: Set<Int> = [0, s.count - 1]
    var todo = [(0, s.count - 1)]
    while let (i, j) = todo.popLast() {
        if j - i < 2 { continue }
        let d = s[j] - s[i]
        let L2 = d.x * d.x + d.y * d.y
        var best = -Double.infinity, k = 0
        for m in 0..<(j - i - 1) {
            let p = s[i + 1 + m] - s[i]
            let t = L2 != 0 ? min(max((p.x * d.x + p.y * d.y) / L2, 0), 1) : 0
            let ex = p.x - t * d.x, ey = p.y - t * d.y
            let far = (ex * ex + ey * ey).squareRoot()
            if far > best { best = far; k = m }
        }
        if best > tol {
            keep.insert(i + 1 + k)
            todo += [(i, i + 1 + k), (i + 1 + k, j)]
        }
    }
    return keep.sorted()
}

func chaikin(_ input: [P2], closed: Bool = false, times: Int = 4) -> [P2] {
    var c = input
    for _ in 0..<times {
        if c.count < 3 { break }
        let n = closed ? c.count : c.count - 1
        var cut: [P2] = []
        cut.reserveCapacity(2 * n)
        for i in 0..<n {
            let a = c[i], b = c[closed ? (i + 1) % c.count : i + 1]
            cut.append(P2(x: 0.75 * a.x + 0.25 * b.x, y: 0.75 * a.y + 0.25 * b.y))
            cut.append(P2(x: 0.25 * a.x + 0.75 * b.x, y: 0.25 * a.y + 0.75 * b.y))
        }
        if !closed {
            cut[0] = c[0]
            cut[cut.count - 1] = c[c.count - 1]
        }
        c = cut
    }
    return closed ? c + [c[0]] : c
}

func lengths(_ c: [P2]) -> [Double] {
    var out = [0.0]
    out.reserveCapacity(c.count)
    for i in 1..<max(c.count, 1) {
        let d = c[i] - c[i - 1]
        out.append(out[i - 1] + (d.x * d.x + d.y * d.y).squareRoot())
    }
    return out
}

func resample(_ c: [P2], _ n: Int) -> [P2] {
    guard c.count >= 2, n > 0 else { return Array(c.prefix(1)) }
    let L = lengths(c)
    var out: [P2] = []
    out.reserveCapacity(n + 1)
    for j in 0...n {
        let t = L[L.count - 1] * Double(j) / Double(n)
        // searchsorted(L[1:], t, side="left")
        var lo = 0, hi = L.count - 1
        while lo < hi {
            let mid = (lo + hi) / 2
            if L[1 + mid] < t { lo = mid + 1 } else { hi = mid }
        }
        let i = min(lo, c.count - 2)
        let span = L[i + 1] - L[i]
        let f = span > 0 ? min(1, (t - L[i]) / span) : 0
        out.append(P2(x: c[i].x + f * (c[i + 1].x - c[i].x), y: c[i].y + f * (c[i + 1].y - c[i].y)))
    }
    return out
}

func curve(_ s: [P2], grid: Double) -> [P2] {
    var u: [P2] = []
    for (i, p) in s.enumerated() where i == 0 || p.x != s[i - 1].x || p.y != s[i - 1].y { u.append(p) }
    if grid == 0 || u.count < 3 { return s }
    let c = corners(u, tol: grid / 2).map { u[$0] }
    let m = c.count
    var cuts = [0]
    if m >= 3 {
        for k in 0..<(m - 2) where sharp(c[k + 1] - c[k], c[k + 2] - c[k + 1]) { cuts.append(k + 1) }
    }
    cuts.append(m - 1)
    let gap = c[m - 1] - c[0]
    let pieces: [[P2]]
    if m > 4, cuts.count == 2, (gap.x * gap.x + gap.y * gap.y).squareRoot() < grid, !sharp(c[0] - c[m - 2], c[1] - c[0]) {
        pieces = [chaikin(Array(c[0..<(m - 1)]), closed: true)]
    } else {
        pieces = zip(cuts, cuts.dropFirst()).map { chaikin(Array(c[$0...$1])) }
    }
    var ends: [Double] = []
    var total = 0.0
    for q in pieces {
        total += lengths(q).last ?? 0
        ends.append(total)
    }
    if total == 0 { return s }
    var counts: [Int] = []
    var prev = 0.0
    for e in ends {
        let f = (e / total * Double(s.count - 1) + 0.5).rounded(.down)
        counts.append(max(Int(f - prev), 1))
        prev = f
    }
    while counts.reduce(0, +) > s.count - 1 {
        let k = counts.firstIndex(of: counts.max()!)!
        counts[k] -= 1
    }
    var out: [P2] = []
    for (i, (q, k)) in zip(pieces, counts).enumerated() {
        let r = resample(q, k)
        out += i == 0 ? r : Array(r.dropFirst())
    }
    return out
}

/// Lay words out left to right, wrapping at `lineWidth` (pen.py's `layout`). Units are model units.
public func layout(_ words: [[PenPoint]], lineWidth: Double = 8, lineHeight: Double = 0.55, space: Double = 0.16) -> [[PenPoint]] {
    var placed: [[PenPoint]] = []
    var x = 0.0, y = 0.0
    for w in words where !w.isEmpty {
        let minX = w.map(\.x).min()!
        var p = w.map { PenPoint(x: $0.x - minX, y: $0.y, down: $0.down) }
        let width = p.map(\.x).max()!
        if x > 0, x + width > lineWidth { x = 0; y += lineHeight }
        for i in p.indices { p[i].x += x; p[i].y += y }
        placed.append(p)
        x += width + space
    }
    return placed
}

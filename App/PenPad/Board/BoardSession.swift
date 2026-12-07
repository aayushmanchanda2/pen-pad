import AVFoundation
import PencilKit
import PenKit
import SwiftUI

/// Loads the handwriting model once, off the main thread.
enum PenEngine {
    static let shared: Task<Pen?, Never> = Task.detached(priority: .userInitiated) { try? Pen() }
}

/// One open board: owns the canvas, runs Claude's turns, and saves.
@MainActor
final class BoardSession: ObservableObject {
    @Published var board: BoardFile
    @Published var thinking = false
    @Published var message: String?
    @Published var openURL: URL?

    let store: BoardStore
    let canvas: BoardCanvasView
    private var lastStrokeCount: Int
    private var autoTimer: Timer?
    private var saveTimer: Timer?
    private var pendingSend = false
    private let speaker = AVSpeechSynthesizer()

    init(board: BoardFile, store: BoardStore) {
        self.board = board
        self.store = store
        let drawing = store.drawing(board.id)
        canvas = BoardCanvasView(drawing: drawing, cards: board.cards)
        lastStrokeCount = drawing.strokes.count
        canvas.initialViewport = board.viewport
        let id = board.id
        canvas.assetURL = { [store] name in store.assetURL(id, name) }
        canvas.onUserBeganInk = { [weak self] in
            self?.autoTimer?.invalidate()
            self?.canvas.hideHint()
        }
        canvas.onUserEndedInk = { [weak self] in self?.userEndedInk() }
        canvas.onDrawingChanged = { [weak self] in self?.scheduleSave() }
        canvas.onCardsChanged = { [weak self] in self?.scheduleSave() }
        canvas.onPencilDoubleTap = { [weak self] in self?.send() }
        canvas.onOpenCard = { [weak self] card in
            guard let self, let a = card.asset else { return }
            self.openURL = self.store.assetURL(self.board.id, a)
        }
    }

    // MARK: Sending

    private func userEndedInk() {
        scheduleSave()
        guard Prefs.autoSend else { return }
        if thinking { pendingSend = true; return }
        autoTimer?.invalidate()
        autoTimer = Timer.scheduledTimer(withTimeInterval: max(0.5, Prefs.autoSendDelay), repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.canvas.inkBounds(after: min(self.lastStrokeCount, self.canvas.strokeCount)) != nil else { return }
                self.send()
            }
        }
    }

    private var brain: BoardBrain {
        if Prefs.forceMock { return MockBrain(hasKey: true) }
        if let key = Keychain.apiKey { return ClaudeClient(apiKey: key, model: Prefs.model) }
        return MockBrain(hasKey: false)
    }

    func send(spoken: String? = nil) {
        autoTimer?.invalidate()
        guard !thinking else { pendingSend = true; return }
        thinking = true
        message = nil
        canvas.hideHint()
        let newInk = canvas.inkBounds(after: min(lastStrokeCount, canvas.strokeCount))
        canvas.showThinking(near: newInk)
        let snap = canvas.snapshot()
        let inkPx = newInk.map(snap.toPixels)
        let text = Prompt.user(mode: board.mode, skillMap: board.skillMap, notes: board.notes, cards: cardSummaries(snap),
                               spoken: spoken, newInk: inkPx, imageSize: snap.size, firstTurn: board.history.isEmpty)
        let input = TurnInput(png: snap.png, imageSize: snap.size, text: text, newInk: inkPx, history: board.history, spoken: spoken)
        lastStrokeCount = canvas.strokeCount
        let brain = self.brain
        Task {
            do {
                let (reply, raw) = try await brain.reply(to: input)
                await apply(reply, snapshot: snap)
                canvas.hideThinking()
                board.history.append(Turn(user: text, reply: raw))
                if board.history.count > 40 { board.history.removeFirst(board.history.count - 40) }
            } catch {
                canvas.hideThinking()
                message = error.localizedDescription
            }
            lastStrokeCount = canvas.strokeCount
            thinking = false
            save()
            if pendingSend {
                pendingSend = false
                send()
            }
        }
    }

    private func cardSummaries(_ s: BoardSnapshot) -> [String] {
        let view = CGRect(origin: s.origin, size: CGSize(width: s.size.width / s.scale, height: s.size.height / s.scale))
        return canvas.cards.filter { $0.frame.intersects(view) }.map { c in
            let r = s.toPixels(c.frame)
            let content = c.kind == .skillMap ? "" : String((c.title.map { $0 + ": " } ?? "").appending(c.text).prefix(300))
            return "- \(c.kind.rawValue)\(c.byClaude ? " (yours)" : "") at x \(Int(r.minX))-\(Int(r.maxX)), y \(Int(r.minY))-\(Int(r.maxY))"
                + (content.isEmpty ? "" : ": \(content)")
        }
    }

    // MARK: Applying Claude's reply

    func apply(_ reply: BoardReply, snapshot s: BoardSnapshot) async {
        if let m = Mode(rawValue: reply.mode), m != board.mode {
            withAnimation(Theme.spring) { board.mode = m }
        }
        if !reply.notes.isEmpty { board.notes = reply.notes }
        if !reply.next.isEmpty { board.next = reply.next }
        var raised: Set<String> = []
        if !reply.skill_map.topic.isEmpty {
            let before = Dictionary(board.skillMap?.skills.map { ($0.name, $0.level) } ?? [], uniquingKeysWith: { a, _ in a })
            raised = Set(reply.skill_map.skills.filter { $0.level > (before[$0.name] ?? $0.level) }.map(\.name))
            board.skillMap = reply.skill_map
            upsertSkillCard(reply.skill_map, raised: raised)
        }
        if Prefs.speak, !reply.say.isEmpty {
            try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
            speaker.speak(AVSpeechUtterance(string: reply.say))
        }
        for a in reply.actions {
            switch a.type {
            case "write": await write(a, s)
            case "draw", "mark": await draw(a, s)
            case "sticky": addSticky(a, s)
            default: break
            }
        }
        if !raised.isEmpty { await celebrate() }
    }

    /// A level went up: a quiet chime, a success tap, and a small star by the skill map. Nothing bigger.
    private func celebrate() async {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Chime.play(.levelUp)
        guard let card = canvas.cards.first(where: { $0.kind == .skillMap }) else { return }
        let r = lineHeight * 0.45
        let c = CGPoint(x: card.x + card.width + r * 1.6, y: card.y + r * 1.4)
        let star = (0...10).map { i -> CGPoint in
            let a = -CGFloat.pi / 2 + CGFloat(i) * .pi / 5
            let k = i % 2 == 0 ? r : r * 0.45
            return CGPoint(x: c.x + k * cos(a), y: c.y + k * sin(a))
        }
        await canvas.animate([Self.stroke(Self.densify(star, step: max(2, 5 / canvas.zoom)), color: Ink.claude,
                                          width: max(1.5, 2.6 / canvas.zoom))], speed: 700 / canvas.zoom)
    }

    /// Board points per written line at the current zoom.
    private var lineHeight: CGFloat { CGFloat(Prefs.inkSize) / canvas.zoom }

    private func write(_ a: BoardAction, _ s: BoardSnapshot) async {
        let widthBoard = a.width > 0 ? CGFloat(a.width) / s.scale : s.size.width / s.scale * 0.45
        await writeText(a.text, at: s.toBoard(a.x, a.y), width: widthBoard)
    }

    /// Write on the board without asking Claude, for local moments like a finished focus timer.
    func writeLocally(_ text: String) async {
        let v = canvas.visibleRect
        var origin = CGPoint(x: v.minX + v.width * 0.1, y: v.minY + v.height * 0.2)
        if let b = canvas.inkBounds(after: max(0, canvas.strokeCount - 40)),
           v.contains(CGPoint(x: b.minX, y: b.maxY + lineHeight * 1.6)) {
            origin = CGPoint(x: b.minX, y: b.maxY + lineHeight * 0.6)
        }
        canvas.showThinking(near: CGRect(origin: origin, size: .zero))
        await writeText(text, at: origin, width: v.width * 0.45)
        canvas.hideThinking()
        lastStrokeCount = canvas.strokeCount
        save()
    }

    private func writeText(_ raw: String, at origin: CGPoint, width widthBoard: CGFloat) async {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let lh = lineHeight
        let unit = lh / 0.55
        guard !Prefs.typed, let pen = await PenEngine.shared.value else {
            return typed(text, at: origin, width: widthBoard)
        }
        let hand = Prefs.hand
        let lineUnits = Double(max(3, min(16, widthBoard / unit)))
        let words = await Task.detached(priority: .userInitiated) {
            PenKit.layout(pen.write(text, writer: hand), lineWidth: lineUnits)
        }.value
        let all = words.flatMap { $0 }
        guard let minX = all.map(\.x).min(), let minY = all.map(\.y).min(),
              let maxX = all.map(\.x).max(), let maxY = all.map(\.y).max() else { return }
        let rect = clearSpot(for: CGRect(x: origin.x, y: origin.y, width: (maxX - minX) * unit, height: (maxY - minY) * unit))
        let width = max(1.2, lh * 0.075)
        let strokes = words.flatMap { word in
            strokeRanges(word).map { r in
                Self.stroke(word[r].map { CGPoint(x: rect.minX + ($0.x - minX) * unit, y: rect.minY + ($0.y - minY) * unit) },
                            color: Ink.claude, width: width)
            }
        }
        canvas.reveal(rect)
        await canvas.animate(strokes, speed: lh * 16)
    }

    private func typed(_ text: String, at origin: CGPoint, width: CGFloat) {
        let lines = max(1, CGFloat(text.count) * 11 / max(width, 100))
        canvas.addCard(Card(kind: .text, x: origin.x, y: origin.y, width: max(width, 160), height: 40 + 28 * lines.rounded(.up),
                            text: text, color: "clear", byClaude: true))
    }

    /// Move a block of new writing down until it no longer sits on existing ink or cards.
    private func clearSpot(for rect: CGRect) -> CGRect {
        var r = rect
        let obstacles = canvas.obstacles(near: rect)
        for _ in 0..<12 {
            let area = r.width * r.height
            guard let hit = obstacles.first(where: {
                let i = $0.intersection(r)
                return !i.isNull && i.width * i.height > 0.1 * area
            }) else { break }
            r.origin.y = hit.maxY + lineHeight * 0.35
        }
        return r
    }

    private func draw(_ a: BoardAction, _ s: BoardSnapshot) async {
        let color = Ink.color(a.type == "mark" && a.color == "claude" ? "red" : a.color)
        let z = canvas.zoom
        let w = max(1.5, 3.2 / z)
        let pts = a.points.filter { $0.count >= 2 }.map { s.toBoard($0[0], $0[1]) }
        let at = s.toBoard(a.x, a.y)
        let m = lineHeight * 0.9
        var paths: [[CGPoint]] = []
        switch a.shape {
        case "arrow" where pts.count >= 2:
            paths.append(pts)
            let tip = pts[pts.count - 1], from = pts[pts.count - 2]
            let angle = atan2(tip.y - from.y, tip.x - from.x)
            for side in [-1.0, 1.0] {
                let t = angle + .pi + side * 0.5
                paths.append([tip, CGPoint(x: tip.x + cos(t) * m * 0.6, y: tip.y + sin(t) * m * 0.6)])
            }
        case "rect" where pts.count >= 2:
            let p = pts[0], q = pts[1]
            paths.append([p, CGPoint(x: q.x, y: p.y), q, CGPoint(x: p.x, y: q.y), p])
        case "ellipse":
            let (c, rx, ry): (CGPoint, CGFloat, CGFloat) = pts.count >= 2
                ? (CGPoint(x: (pts[0].x + pts[1].x) / 2, y: (pts[0].y + pts[1].y) / 2), abs(pts[1].x - pts[0].x) / 2, abs(pts[1].y - pts[0].y) / 2)
                : (at, m, m)
            // A hand-drawn loop: slightly uneven, overshooting where it closes.
            let phase = CGFloat.random(in: 0...(2 * .pi))
            paths.append((0...52).map { i in
                let t = -CGFloat.pi / 2 + 2 * .pi * 1.06 * CGFloat(i) / 52
                let wobble = 1 + 0.035 * sin(3 * t + phase)
                return CGPoint(x: c.x + rx * wobble * cos(t), y: c.y + ry * wobble * sin(t))
            })
        case "tick":
            paths.append([CGPoint(x: at.x, y: at.y + m * 0.55), CGPoint(x: at.x + m * 0.35, y: at.y + m * 0.9), CGPoint(x: at.x + m, y: at.y)])
        case "cross":
            paths.append([at, CGPoint(x: at.x + m, y: at.y + m)])
            paths.append([CGPoint(x: at.x + m, y: at.y), CGPoint(x: at.x, y: at.y + m)])
        default:
            if pts.count >= 2 { paths.append(pts) }
        }
        let strokes = paths.map { Self.stroke(Self.densify($0, step: max(2, 6 / z)), color: color, width: w) }
        guard !strokes.isEmpty else { return }
        await canvas.animate(strokes, speed: 1100 / z)
    }

    private func addSticky(_ a: BoardAction, _ s: BoardSnapshot) {
        let p = s.toBoard(a.x, a.y)
        canvas.addCard(Card(kind: .sticky, x: p.x, y: p.y, width: 240, height: 200, text: a.text, byClaude: true))
    }

    private func upsertSkillCard(_ map: SkillMap, raised: Set<String>) {
        let text = map.skills.map { "\($0.name)|\(max(0, min(5, $0.level)))|\($0.focus ? 1 : 0)" }.joined(separator: "\n")
        let width = Double(SkillMapView.width)
        let height = Double(SkillMapView.height(title: map.topic, skills: SkillMapView.parse(text)))
        if var c = canvas.cards.first(where: { $0.kind == .skillMap }) {
            c.text = text
            c.title = map.topic
            c.width = width
            c.height = height
            canvas.updateCard(c, raised: raised)
        } else {
            let v = canvas.visibleRect
            let z = canvas.zoom
            canvas.addCard(Card(kind: .skillMap, x: v.maxX - width - 24 / z, y: v.minY + 90 / z, width: width, height: height,
                                text: text, color: "white", title: map.topic, byClaude: true))
        }
    }

    static func stroke(_ pts: [CGPoint], color: UIColor, width: CGFloat) -> PKStroke {
        var p = pts
        if p.count == 1 { p.append(CGPoint(x: p[0].x + 0.6, y: p[0].y + 0.6)) }
        let points = p.enumerated().map { i, pt in
            PKStrokePoint(location: pt, timeOffset: Double(i) * 0.008, size: CGSize(width: width, height: width),
                          opacity: 1, force: 1, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: color), path: PKStrokePath(controlPoints: points, creationDate: Date()))
    }

    /// Add points along straight segments, so PencilKit's smoothing keeps corners and lines straight.
    static func densify(_ pts: [CGPoint], step: CGFloat) -> [CGPoint] {
        guard let first = pts.first else { return [] }
        var out = [first]
        for (a, b) in zip(pts, pts.dropFirst()) {
            let n = max(1, Int(hypot(b.x - a.x, b.y - a.y) / step))
            for i in 1...n {
                let t = CGFloat(i) / CGFloat(n)
                out.append(CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
            }
        }
        return out
    }

    // MARK: Cards from the toolbar

    func addCard(_ kind: CardKind, text: String = "", asset: String? = nil, title: String? = nil, aspect: CGFloat? = nil) {
        let v = canvas.visibleRect
        var size: CGSize
        switch kind {
        case .sticky: size = CGSize(width: 240, height: 200)
        case .text: size = CGSize(width: 340, height: 120)
        case .image: size = CGSize(width: 420, height: 420 / max(0.2, aspect ?? 1.33))
        case .video: size = CGSize(width: 480, height: 270)
        case .audio: size = CGSize(width: 320, height: 84)
        case .file: size = CGSize(width: 200, height: 220)
        case .skillMap: size = CGSize(width: 380, height: 200)
        }
        let jitter = CGFloat.random(in: -40...40)
        canvas.addCard(Card(kind: kind, x: v.midX - size.width / 2 + jitter, y: v.midY - size.height / 2 + jitter,
                            width: size.width, height: size.height, text: text, asset: asset, title: title))
    }

    func setMode(_ m: Mode) {
        withAnimation(Theme.spring) { board.mode = m }
        save()
    }

    // MARK: Starting

    /// On an empty board, Claude's faint first line: one open question, gone as soon as they write.
    func showStarterIfEmpty() async {
        guard canvas.strokeCount == 0, canvas.cards.isEmpty, !canvas.hasHint else { return }
        guard let pen = await PenEngine.shared.value else { return }
        let hand = Prefs.hand
        let words = await Task.detached(priority: .userInitiated) {
            PenKit.layout(pen.write("What are we working on?", writer: hand), lineWidth: 16)
        }.value
        let all = words.flatMap { $0 }
        guard canvas.strokeCount == 0, let minX = all.map(\.x).min(), let minY = all.map(\.y).min() else { return }
        let v = canvas.visibleRect
        let lh = lineHeight * 1.15
        let unit = lh / 0.55
        let origin = CGPoint(x: v.minX + v.width * 0.1, y: v.minY + v.height * 0.2)
        let strokes = words.flatMap { word in
            strokeRanges(word).map { r in
                Self.stroke(word[r].map { CGPoint(x: origin.x + ($0.x - minX) * unit, y: origin.y + ($0.y - minY) * unit) },
                            color: Ink.claude, width: max(1.2, lh * 0.075))
            }
        }
        canvas.showHint(strokes)
    }

    // MARK: Saving

    private func scheduleSave() {
        saveTimer?.invalidate()
        saveTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.save() }
        }
    }

    func save() {
        saveTimer?.invalidate()
        board.cards = canvas.cards
        board.viewport = canvas.viewport
        store.save(board, drawing: canvas.canvas.drawing)
    }

    // MARK: Demo content for UI tests and screenshots

    func seedDemo(_ kind: String) async {
        canvas.hideHint(animated: false)
        let v = canvas.visibleRect
        let lh = lineHeight
        if kind == "ttt" {
            let size = lh * 6, x0 = v.midX - size / 2, y0 = v.minY + v.height * 0.25
            let c = size / 3
            var paths: [[CGPoint]] = [
                [CGPoint(x: x0 + c, y: y0), CGPoint(x: x0 + c + 4, y: y0 + size)],
                [CGPoint(x: x0 + 2 * c, y: y0 - 3), CGPoint(x: x0 + 2 * c - 2, y: y0 + size)],
                [CGPoint(x: x0, y: y0 + c), CGPoint(x: x0 + size, y: y0 + c + 3)],
                [CGPoint(x: x0 + 2, y: y0 + 2 * c), CGPoint(x: x0 + size, y: y0 + 2 * c - 2)],
            ]
            let m = c * 0.25
            paths.append([CGPoint(x: x0 + m, y: y0 + m), CGPoint(x: x0 + c - m, y: y0 + c - m)])
            paths.append([CGPoint(x: x0 + c - m, y: y0 + m), CGPoint(x: x0 + m, y: y0 + c - m)])
            let grid = paths.map { Self.stroke(Self.densify($0, step: 6), color: .black, width: 3) }
            if Prefs.scene != nil { await canvas.animate(grid, speed: 900, withNib: false); return }
            var d = canvas.canvas.drawing
            d.strokes += grid
            canvas.canvas.drawing = d
            return
        }
        guard let pen = await PenEngine.shared.value else { return }
        let scene = Prefs.scene.flatMap(FootageScene.init(rawValue:))
        let question = scene?.question ?? "teach me binary search"
        let words = PenKit.layout(pen.write(question, writer: "xi7dy"), lineWidth: 12)
        let all = words.flatMap { $0 }
        guard let minX = all.map(\.x).min(), let minY = all.map(\.y).min() else { return }
        let unit = lh / 0.55
        let origin = CGPoint(x: v.minX + v.width * 0.12, y: v.minY + v.height * 0.18)
        var strokes: [PKStroke] = []
        for w in words {
            for r in strokeRanges(w) {
                strokes.append(Self.stroke(w[r].map { CGPoint(x: origin.x + ($0.x - minX) * unit, y: origin.y + ($0.y - minY) * unit) },
                                           color: .black, width: max(1.2, lh * 0.075)))
            }
        }
        if scene != nil {
            // Footage: write the question out stroke by stroke, like a hand, with no Claude nib.
            await canvas.animate(strokes, speed: lh * 12, withNib: false)
            return
        }
        var d = canvas.canvas.drawing
        d.strokes += strokes
        canvas.canvas.drawing = d
    }
}

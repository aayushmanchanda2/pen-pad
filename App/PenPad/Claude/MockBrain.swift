import CoreGraphics
import Foundation

/// Canned replies for UI tests and for when no API key is set, so the board works offline.
struct MockBrain: BoardBrain {
    var hasKey: Bool

    func reply(to input: TurnInput) async throws -> (reply: BoardReply, raw: String) {
        try await Task.sleep(nanoseconds: 600_000_000)
        let ink = input.newInk ?? CGRect(x: input.imageSize.width * 0.3, y: input.imageSize.height * 0.3, width: 200, height: 60)
        let below = (x: Double(ink.minX), y: Double(ink.maxY) + 40)
        func write(_ text: String, x: Double, y: Double, width: Double = 700) -> BoardAction {
            BoardAction(type: "write", text: text, x: x, y: y, width: width, shape: "none", points: [], color: "claude")
        }
        var reply: BoardReply
        let spoken = (input.spoken ?? "").lowercased()
        if let scene = Prefs.scene.flatMap(FootageScene.init(rawValue:)), let r = scene.reply(ink: ink) {
            reply = r
        } else if !hasKey && !Prefs.forceMock {
            reply = BoardReply(say: "I need a key first.", mode: "partner",
                               actions: [write("Hi! Add your Claude key in Settings, then ask me anything", x: below.x, y: below.y)],
                               skill_map: SkillMap(topic: "", skills: []), notes: "", next: "")
        } else if spoken.contains("tic") || ProcessInfo.processInfo.arguments.contains("ttt") {
            // Draw an O in the middle-right cell of a grid around the newest ink.
            let cx = Double(ink.midX) + Double(ink.width) / 3, cy = Double(ink.midY)
            let r = Double(min(ink.width, ink.height)) / 8
            reply = BoardReply(say: "My move.", mode: "play",
                               actions: [BoardAction(type: "draw", text: "", x: 0, y: 0, width: 0, shape: "ellipse",
                                                     points: [[cx - r, cy - r], [cx + r, cy + r]], color: "claude"),
                                         write("Your turn!", x: Double(ink.maxX) + 30, y: Double(ink.minY))],
                               skill_map: SkillMap(topic: "", skills: []), notes: "", next: "")
        } else {
            reply = BoardReply(
                say: "Quick answer, or a proper lesson?", mode: "teach",
                actions: [write("Quick answer, or a proper lesson?", x: below.x, y: below.y)],
                skill_map: SkillMap(topic: "Binary search", skills: [
                    Skill(name: "Sorted input", level: 2, focus: false),
                    Skill(name: "Middle index", level: 1, focus: true),
                    Skill(name: "Halving the range", level: 1, focus: false),
                    Skill(name: "Loop end condition", level: 0, focus: false),
                    Skill(name: "Off-by-one bugs", level: 0, focus: false),
                ]),
                notes: "Started binary search. Waiting on quick vs proper.",
                next: "Choose: quick answer or a proper lesson")
        }
        let raw = String(decoding: try JSONEncoder().encode(reply), as: UTF8.self)
        return (reply, raw)
    }
}

/// Scripted turns for recording marketing footage of the real app (UI tests only, `-scene <name>`).
enum FootageScene: String {
    case hero, leaves, lesson, ttt

    /// What "you" write first, in the black pen.
    var question: String {
        switch self {
        case .hero: return "how do I get it"
        case .leaves: return "why do leaves change color"
        case .lesson, .ttt: return "teach me binary search"
        }
    }

    func reply(ink: CGRect) -> BoardReply? {
        let x = Double(ink.minX), y = Double(ink.maxY) + 40
        func write(_ text: String, x: Double, y: Double, width: Double = 700) -> BoardAction {
            BoardAction(type: "write", text: text, x: x, y: y, width: width, shape: "none", points: [], color: "claude")
        }
        func draw(_ shape: String, _ points: [[Double]], color: String = "claude") -> BoardAction {
            BoardAction(type: "draw", text: "", x: 0, y: 0, width: 0, shape: shape, points: points, color: color)
        }
        let underline = draw("line", [[Double(ink.minX) - 6, Double(ink.maxY) + 12], [Double(ink.maxX) + 10, Double(ink.maxY) + 8]])
        switch self {
        case .hero:
            return BoardReply(say: "", mode: "partner",
                              actions: [underline, write("Grab your iPad and Pencil, then ask me anything like this", x: x, y: y + 10)],
                              skill_map: SkillMap(topic: "", skills: []), notes: "", next: "")
        case .leaves:
            // The answer, a leaf drawn beside it, and a sticky to try. Nothing overlaps the words.
            let lx = x + 650, ly = y - 20, size = 130.0
            let base = (x: lx, y: ly + size), tip = (x: lx + size, y: ly)
            let dx = tip.x - base.x, dy = tip.y - base.y, len = (dx * dx + dy * dy).squareRoot()
            let nx = -dy / len, ny = dx / len, w = size * 0.32
            let side: (Double) -> [[Double]] = { sign in
                stride(from: 0.0, through: 1.0, by: 1.0 / 14).map { t -> [Double] in
                    let bulge = sign * w * sin(Double.pi * t) * (1 - 0.35 * t)
                    return [base.x + dx * t + nx * bulge, base.y + dy * t + ny * bulge]
                }
            }
            let leaf = side(1) + side(-1).reversed()
            let vein: [[Double]] = [[base.x - 14, base.y + 22], [base.x + dx * 0.85, base.y + dy * 0.85]]
            return BoardReply(
                say: "", mode: "teach",
                actions: [write("Less sunlight, so the green fades. The yellow was hiding under it all summer!", x: x, y: y, width: 620),
                          draw("line", leaf), draw("line", vein),
                          BoardAction(type: "sticky", text: "Try it: find one yellow leaf and one red leaf. Why is red different?",
                                      x: x + 380, y: y + 160, width: 240, shape: "none", points: [], color: "claude")],
                skill_map: SkillMap(topic: "Why leaves change", skills: [
                    Skill(name: "Chlorophyll is green", level: 2, focus: false),
                    Skill(name: "Less daylight in fall", level: 1, focus: true),
                    Skill(name: "Hidden yellow pigments", level: 1, focus: false),
                    Skill(name: "Red is made new", level: 0, focus: false),
                ]),
                notes: "Leaves: covered chlorophyll and yellow.", next: "Find a red leaf")
        case .lesson:
            // A first lesson step: a number line, halved by one question.
            let ny = y + 250
            var arc: [[Double]] = []
            for i in 0...16 {
                let t = Double(i) / 16
                let px: Double = x + 300 + 300 * t
                let lift: Double = 46 * sin(Double.pi * t)
                arc.append([px, ny - 14 - lift])
            }
            return BoardReply(
                say: "", mode: "teach",
                actions: [write("Think of a number from 1 to 100 and I can find it in 7 guesses", x: x, y: y, width: 640),
                          draw("line", [[x, ny], [x + 600, ny]]),
                          draw("line", [[x, ny - 12], [x, ny + 12]]), draw("line", [[x + 300, ny - 12], [x + 300, ny + 12]]),
                          draw("line", [[x + 600, ny - 12], [x + 600, ny + 12]]),
                          write("1", x: x - 10, y: ny + 24, width: 80), write("50", x: x + 280, y: ny + 24, width: 100),
                          write("100", x: x + 570, y: ny + 24, width: 140),
                          draw("line", arc),
                          write("Bigger than 50?", x: x + 330, y: ny - 130, width: 400)],
                skill_map: SkillMap(topic: "Binary search", skills: [
                    Skill(name: "Sorted input", level: 2, focus: false),
                    Skill(name: "Middle index", level: 1, focus: true),
                    Skill(name: "Halving the range", level: 1, focus: false),
                    Skill(name: "Loop end condition", level: 0, focus: false),
                ]),
                notes: "Binary search lesson: number guessing, step 1.", next: "Answer: bigger than 50?")
        case .ttt:
            return nil
        }
    }
}

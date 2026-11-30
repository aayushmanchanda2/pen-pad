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
        if !hasKey && !Prefs.forceMock {
            reply = BoardReply(say: "I need a key first.", mode: "partner",
                               actions: [write("Hi! Add your Claude key in Settings, then write to me.", x: below.x, y: below.y)],
                               skill_map: SkillMap(topic: "", skills: []), notes: "")
        } else if spoken.contains("tic") || ProcessInfo.processInfo.arguments.contains("ttt") {
            // Draw an O in the middle-right cell of a grid around the newest ink.
            let cx = Double(ink.midX) + Double(ink.width) / 3, cy = Double(ink.midY)
            let r = Double(min(ink.width, ink.height)) / 8
            reply = BoardReply(say: "My move.", mode: "play",
                               actions: [BoardAction(type: "draw", text: "", x: 0, y: 0, width: 0, shape: "ellipse",
                                                     points: [[cx - r, cy - r], [cx + r, cy + r]], color: "claude"),
                                         write("Your turn!", x: Double(ink.maxX) + 30, y: Double(ink.minY))],
                               skill_map: SkillMap(topic: "", skills: []), notes: "")
        } else {
            reply = BoardReply(
                say: "Quick answer, or a proper lesson?", mode: "teach",
                actions: [write("Quick answer, or a proper lesson?", x: below.x, y: below.y),
                          BoardAction(type: "mark", text: "", x: Double(ink.maxX) + 20, y: Double(ink.minY), width: 0,
                                      shape: "tick", points: [], color: "green")],
                skill_map: SkillMap(topic: "Binary search", skills: [
                    Skill(name: "Sorted input", level: 2, focus: false),
                    Skill(name: "Middle index", level: 1, focus: true),
                    Skill(name: "Halving the range", level: 1, focus: false),
                    Skill(name: "Loop end condition", level: 0, focus: false),
                    Skill(name: "Off-by-one bugs", level: 0, focus: false),
                ]),
                notes: "Started binary search. Waiting on quick vs proper.")
        }
        let raw = String(decoding: try JSONEncoder().encode(reply), as: UTF8.self)
        return (reply, raw)
    }
}

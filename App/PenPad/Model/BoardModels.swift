import CoreGraphics
import Foundation

enum CardKind: String, Codable, CaseIterable {
    case sticky, text, image, audio, video, file, skillMap
}

/// Something placed on the board other than ink. Positions are in board points.
struct Card: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: CardKind
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var z: Int = 0
    var text: String = ""
    var color: String = "yellow"
    /// File name inside the board's `assets` folder, for image, audio, video and file cards.
    var asset: String?
    var title: String?
    var byClaude = false

    var frame: CGRect {
        get { CGRect(x: x, y: y, width: width, height: height) }
        set { x = newValue.minX; y = newValue.minY; width = newValue.width; height = newValue.height }
    }
}

enum Mode: String, Codable, CaseIterable, Identifiable {
    case partner, teach, play, answer
    var id: String { rawValue }
    var label: String {
        switch self {
        case .partner: return "Partner"
        case .teach: return "Teach"
        case .play: return "Play"
        case .answer: return "Answer"
        }
    }
    var symbol: String {
        switch self {
        case .partner: return "lightbulb"
        case .teach: return "graduationcap"
        case .play: return "gamecontroller"
        case .answer: return "text.bubble"
        }
    }
}

struct Skill: Codable, Equatable {
    var name: String
    var level: Int
    var focus: Bool
}

struct SkillMap: Codable, Equatable {
    var topic: String
    var skills: [Skill]
}

/// One exchange, kept so Claude remembers the lesson. `reply` is Claude's raw JSON.
struct Turn: Codable {
    var user: String
    var reply: String
    var date = Date()
}

struct Viewport: Codable, Equatable {
    var x: Double
    var y: Double
    var zoom: Double
}

/// Everything about a board except its ink, which is saved next to it as `drawing.data`.
struct BoardFile: Codable, Identifiable {
    var id: UUID
    var name: String
    var created: Date
    var modified: Date
    var cards: [Card] = []
    var mode: Mode = .partner
    var skillMap: SkillMap?
    /// Claude's private teaching notes (what was covered, misconceptions), carried between turns.
    var notes: String = ""
    var history: [Turn] = []
    var viewport: Viewport?
    /// Claude's one-line next step, shown on the board list so picking up again takes one tap.
    var next: String?
}

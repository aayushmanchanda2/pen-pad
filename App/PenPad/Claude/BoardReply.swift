import Foundation

/// What Claude sends back each turn. Every field is required so the schema stays strict;
/// unused fields come back empty.
struct BoardReply: Codable, Equatable {
    /// One short line. Spoken aloud when spoken replies are on. Never written on the board.
    var say: String
    /// partner, teach, play or answer.
    var mode: String
    var actions: [BoardAction]
    /// The skill map in Teach mode. An empty topic means "no change".
    var skill_map: SkillMap
    /// Private teaching notes carried to the next turn. Empty means "keep the previous notes".
    var notes: String
    /// The very next step for them, in a few words, shown on the board list. Empty means "keep the previous one".
    var next: String
}

struct BoardAction: Codable, Equatable {
    /// write, draw, sticky or mark.
    var type: String
    var text: String
    /// Top-left corner in snapshot pixels.
    var x: Double
    var y: Double
    /// Line width for write, in snapshot pixels.
    var width: Double
    /// For draw and mark: polyline, arrow, rect, ellipse, tick, cross.
    var shape: String
    /// For draw: [[x, y], ...] in snapshot pixels.
    var points: [[Double]]
    /// claude, red, green, blue or black.
    var color: String
}

enum ReplySchema {
    static let json: [String: Any] = {
        let skill: [String: Any] = [
            "type": "object", "additionalProperties": false,
            "required": ["name", "level", "focus"],
            "properties": [
                "name": ["type": "string"],
                "level": ["type": "integer"],
                "focus": ["type": "boolean"],
            ],
        ]
        let action: [String: Any] = [
            "type": "object", "additionalProperties": false,
            "required": ["type", "text", "x", "y", "width", "shape", "points", "color"],
            "properties": [
                "type": ["type": "string", "enum": ["write", "draw", "sticky", "mark"]],
                "text": ["type": "string"],
                "x": ["type": "number"],
                "y": ["type": "number"],
                "width": ["type": "number"],
                "shape": ["type": "string", "enum": ["none", "polyline", "arrow", "rect", "ellipse", "tick", "cross"]],
                "points": ["type": "array", "items": ["type": "array", "items": ["type": "number"]]],
                "color": ["type": "string", "enum": ["claude", "red", "green", "blue", "black"]],
            ],
        ]
        return [
            "type": "object", "additionalProperties": false,
            "required": ["say", "mode", "actions", "skill_map", "notes", "next"],
            "properties": [
                "say": ["type": "string"],
                "mode": ["type": "string", "enum": ["partner", "teach", "play", "answer"]],
                "actions": ["type": "array", "items": action],
                "skill_map": [
                    "type": "object", "additionalProperties": false,
                    "required": ["topic", "skills"],
                    "properties": ["topic": ["type": "string"], "skills": ["type": "array", "items": skill]],
                ],
                "notes": ["type": "string"],
                "next": ["type": "string"],
            ],
        ]
    }()
}

import CoreGraphics
import Foundation

struct TurnInput {
    var png: Data
    var imageSize: CGSize
    var text: String
    var newInk: CGRect?
    var history: [Turn]
    var spoken: String?
}

protocol BoardBrain {
    func reply(to input: TurnInput) async throws -> (reply: BoardReply, raw: String)
}

enum ClaudeError: LocalizedError {
    case noKey
    case http(Int, String)
    case refusal
    case badReply(String)

    var errorDescription: String? {
        switch self {
        case .noKey: return "Add your Claude API key in Settings."
        case .http(401, _): return "Claude rejected the API key. Check it in Settings."
        case .http(429, _): return "Claude is rate limited. Try again in a moment."
        case .http(let code, let body): return "Claude error \(code): \(body.prefix(200))"
        case .refusal: return "Claude declined to answer that."
        case .badReply(let s): return "Claude's reply could not be read: \(s)"
        }
    }
}

/// Raw HTTPS to the Messages API. Model ids and request parameters live only here.
struct ClaudeClient: BoardBrain {
    let apiKey: String
    let model: ClaudeModel

    func reply(to input: TurnInput) async throws -> (reply: BoardReply, raw: String) {
        var messages: [[String: Any]] = []
        for t in input.history.suffix(8) {
            messages.append(["role": "user", "content": t.user])
            messages.append(["role": "assistant", "content": t.reply])
        }
        messages.append([
            "role": "user",
            "content": [
                ["type": "image", "source": ["type": "base64", "media_type": "image/png",
                                             "data": input.png.base64EncodedString()]],
                ["type": "text", "text": input.text],
            ],
        ])
        var body: [String: Any] = [
            "model": model.rawValue,
            "max_tokens": 16000,
            "system": Prompt.system,
            "messages": messages,
            "cache_control": ["type": "ephemeral"],
            "output_config": [
                "effort": "low",
                "format": ["type": "json_schema", "schema": ReplySchema.json],
            ],
        ]
        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2026-10-21", forHTTPHeaderField: "anthropic-version")
        if model.hasServerFallback {
            body["fallbacks"] = "default"
            request.setValue("server-side-fallback-2026-07-01", forHTTPHeaderField: "anthropic-beta")
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw ClaudeError.http(status, String(decoding: data, as: UTF8.self)) }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ClaudeError.badReply("not JSON")
        }
        if json["stop_reason"] as? String == "refusal" { throw ClaudeError.refusal }
        let blocks = json["content"] as? [[String: Any]] ?? []
        let text = blocks.filter { $0["type"] as? String == "text" }.compactMap { $0["text"] as? String }.joined()
        do {
            return (try JSONDecoder().decode(BoardReply.self, from: Data(text.utf8)), text)
        } catch {
            throw ClaudeError.badReply(String(text.prefix(200)))
        }
    }
}

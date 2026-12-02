import Foundation
import PencilKit
import UIKit

/// Boards live as folders in Documents/Boards, so they show in the Files app and survive a reinstall
/// only if exported. Each folder holds board.json, drawing.data and assets/.
@MainActor
final class BoardStore: ObservableObject {
    @Published private(set) var boards: [BoardFile] = []
    nonisolated let root: URL

    init(root: URL? = nil) {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.root = root ?? docs.appendingPathComponent("Boards", isDirectory: true)
        try? FileManager.default.createDirectory(at: self.root, withIntermediateDirectories: true)
        reload()
    }

    func reload() {
        let fm = FileManager.default
        let folders = (try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)) ?? []
        boards = folders.compactMap { load(folder: $0) }.sorted { $0.modified > $1.modified }
    }

    nonisolated func folder(_ id: UUID) -> URL { root.appendingPathComponent(id.uuidString, isDirectory: true) }
    nonisolated func assets(_ id: UUID) -> URL { folder(id).appendingPathComponent("assets", isDirectory: true) }
    nonisolated func assetURL(_ id: UUID, _ name: String) -> URL { assets(id).appendingPathComponent(name) }

    private func load(folder: URL) -> BoardFile? {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("board.json")) else { return nil }
        return try? Self.decoder.decode(BoardFile.self, from: data)
    }

    func board(_ id: UUID) -> BoardFile? { load(folder: folder(id)) }

    @discardableResult
    func create(name: String = "Untitled board") -> BoardFile {
        let now = Date()
        let b = BoardFile(id: UUID(), name: name, created: now, modified: now)
        save(b, drawing: PKDrawing())
        return b
    }

    func save(_ board: BoardFile, drawing: PKDrawing? = nil) {
        var b = board
        b.modified = Date()
        let dir = folder(b.id)
        do {
            try FileManager.default.createDirectory(at: assets(b.id), withIntermediateDirectories: true)
            try Self.encoder.encode(b).write(to: dir.appendingPathComponent("board.json"), options: .atomic)
            if let drawing {
                try drawing.dataRepresentation().write(to: dir.appendingPathComponent("drawing.data"), options: .atomic)
                if let thumb = Self.thumbnail(drawing) {
                    try thumb.write(to: dir.appendingPathComponent("thumbnail.png"), options: .atomic)
                }
            }
        } catch {
            print("Pen Pad: could not save board \(b.id): \(error)")
        }
        if let i = boards.firstIndex(where: { $0.id == b.id }) { boards[i] = b } else { boards.insert(b, at: 0) }
        boards.sort { $0.modified > $1.modified }
    }

    func drawing(_ id: UUID) -> PKDrawing {
        guard let data = try? Data(contentsOf: folder(id).appendingPathComponent("drawing.data")),
              let d = try? PKDrawing(data: data) else { return PKDrawing() }
        return d
    }

    func thumbnail(_ id: UUID) -> UIImage? {
        UIImage(contentsOfFile: folder(id).appendingPathComponent("thumbnail.png").path)
    }

    func rename(_ id: UUID, to name: String) {
        guard var b = board(id) else { return }
        b.name = name.isEmpty ? "Untitled board" : name
        save(b)
    }

    func delete(_ id: UUID) {
        try? FileManager.default.removeItem(at: folder(id))
        boards.removeAll { $0.id == id }
    }

    /// Copy a file into the board's assets and return its new file name.
    func importAsset(from url: URL, board id: UUID) throws -> String {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let name = UUID().uuidString + (url.pathExtension.isEmpty ? "" : "." + url.pathExtension)
        try FileManager.default.createDirectory(at: assets(id), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: url, to: assetURL(id, name))
        return name
    }

    func writeAsset(_ data: Data, ext: String, board id: UUID) throws -> String {
        let name = UUID().uuidString + "." + ext
        try FileManager.default.createDirectory(at: assets(id), withIntermediateDirectories: true)
        try data.write(to: assetURL(id, name), options: .atomic)
        return name
    }

    static func thumbnail(_ drawing: PKDrawing) -> Data? {
        let bounds = drawing.bounds
        guard !bounds.isEmpty else { return nil }
        let scale = min(1, 480 / max(bounds.width, bounds.height))
        var image = UIImage()
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = drawing.image(from: bounds.insetBy(dx: -20, dy: -20), scale: scale)
        }
        return image.pngData()
    }

    static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}

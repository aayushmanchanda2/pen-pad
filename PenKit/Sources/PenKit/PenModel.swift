import Foundation

/// A row-major float matrix, dequantized from the packed model.
public struct Matrix: Sendable {
    public let rows: Int
    public let cols: Int
    public let data: [Float]

    func row(_ r: Int) -> ArraySlice<Float> { data[(r * cols)..<((r + 1) * cols)] }
}

public enum PenModelError: Error, CustomStringConvertible {
    case badMagic
    case badHeader(String)
    case missingTensor(String)
    case unsupported(String)

    public var description: String {
        switch self {
        case .badMagic: return "not a PenKit model file (expected PEN1)"
        case .badHeader(let s): return "bad model header: \(s)"
        case .missingTensor(let s): return "model is missing tensor \(s)"
        case .unsupported(let s): return "model needs a feature PenKit does not have: \(s)"
        }
    }
}

/// The weights and settings of a PenGPT handwriting model, read from a `.pen` file
/// made by `tools/pack_pen.py` from PenGPT's `hand.npz`.
public final class PenModel: Sendable {
    public struct Meta: Codable, Sendable {
        public let format: Int
        public let n_layer: Int
        public let n_head: Int
        public let bands: Int
        public let block_size: Int
        public let grid: Double
        public let max_text_length: Int
        public let text_end: Bool
        public let max_seq_length: Int
        public let vector: Int?
        public let hint: Double?
        public let label_drop: Double?
        public let pen_rotary: Bool?
    }

    struct TensorEntry: Codable {
        let name: String
        let shape: [Int]
        let dtype: String
        let offset: Int
        let scale_offset: Int?
    }

    struct Header: Codable {
        let meta: Meta
        let writers: [String]
        let merges: [Int]
        let tensors: [TensorEntry]
    }

    public let meta: Meta
    public let writers: [String]
    /// Each merge is (a, b, merged): token `merged` is token `a`'s path followed by token `b`'s.
    public let merges: [(Int, Int, Int)]
    let tensors: [String: Matrix]

    /// The handwriting model that ships inside PenKit.
    public static func bundled() throws -> PenModel {
        guard let url = Bundle.module.url(forResource: "hand", withExtension: "pen") else {
            throw PenModelError.missingTensor("bundled hand.pen")
        }
        return try PenModel(contentsOf: url)
    }

    public convenience init(contentsOf url: URL) throws {
        try self.init(data: try Data(contentsOf: url, options: .mappedIfSafe))
    }

    public init(data: Data) throws {
        guard data.count > 8, data.prefix(4) == Data("PEN1".utf8) else { throw PenModelError.badMagic }
        let headerLength = data.withUnsafeBytes { Int($0.loadUnaligned(fromByteOffset: 4, as: UInt32.self).littleEndian) }
        guard 8 + headerLength <= data.count else { throw PenModelError.badHeader("header runs past the end of the file") }
        let header: Header
        do {
            header = try JSONDecoder().decode(Header.self, from: data.subdata(in: 8..<(8 + headerLength)))
        } catch {
            throw PenModelError.badHeader("\(error)")
        }
        let base = (8 + headerLength + 15) / 16 * 16
        guard header.merges.count % 3 == 0 else { throw PenModelError.badHeader("merges are not triples") }

        var tensors: [String: Matrix] = [:]
        try data.withUnsafeBytes { raw in
            for t in header.tensors {
                let count = t.shape.reduce(1, *)
                let rows = t.shape.count == 2 ? t.shape[0] : 1
                let cols = t.shape.count == 2 ? t.shape[1] : count
                let start = base + t.offset
                switch t.dtype {
                case "i8":
                    guard let so = t.scale_offset, start + count <= raw.count, base + so + rows * 4 <= raw.count else {
                        throw PenModelError.badHeader("tensor \(t.name) runs past the end of the file")
                    }
                    let values = [Float](unsafeUninitializedCapacity: count) { buf, n in
                        for r in 0..<rows {
                            let scale = Float(bitPattern: raw.loadUnaligned(fromByteOffset: base + so + r * 4, as: UInt32.self).littleEndian)
                            for c in 0..<cols {
                                let q = raw.load(fromByteOffset: start + r * cols + c, as: Int8.self)
                                buf[r * cols + c] = Float(q) * scale
                            }
                        }
                        n = count
                    }
                    tensors[t.name] = Matrix(rows: rows, cols: cols, data: values)
                case "f32":
                    guard start + count * 4 <= raw.count else {
                        throw PenModelError.badHeader("tensor \(t.name) runs past the end of the file")
                    }
                    let values = [Float](unsafeUninitializedCapacity: count) { buf, n in
                        for i in 0..<count {
                            buf[i] = Float(bitPattern: raw.loadUnaligned(fromByteOffset: start + i * 4, as: UInt32.self).littleEndian)
                        }
                        n = count
                    }
                    tensors[t.name] = Matrix(rows: rows, cols: cols, data: values)
                default:
                    throw PenModelError.badHeader("tensor \(t.name) has unknown dtype \(t.dtype)")
                }
            }
        }

        let m = header.meta
        if (m.vector ?? 0) != 0 { throw PenModelError.unsupported("vector context (a drawing model)") }
        if (m.hint ?? 0) != 0 { throw PenModelError.unsupported("ink and stroke hints") }
        if (m.label_drop ?? 0) != 0 { throw PenModelError.unsupported("guidance") }
        if m.pen_rotary ?? false { throw PenModelError.unsupported("pen rotary") }

        self.meta = m
        self.writers = header.writers
        self.merges = stride(from: 0, to: header.merges.count, by: 3).map {
            (header.merges[$0], header.merges[$0 + 1], header.merges[$0 + 2])
        }
        self.tensors = tensors
    }

    func tensor(_ name: String) throws -> Matrix {
        guard let t = tensors[name] else { throw PenModelError.missingTensor(name) }
        return t
    }
}

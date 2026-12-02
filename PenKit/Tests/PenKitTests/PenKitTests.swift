import Foundation
import XCTest
@testable import PenKit

struct Golden: Decodable {
    struct Raw: Decodable { let text: String; let writer: String; let tokens: [Int]; let done: Bool }
    struct Case: Decodable {
        let text: String
        let writer: String
        let tokens: [[Int]]
        let points: [[[Double]]]
        let layout: [[[Double]]]
    }
    let raw: Raw
    let cases: [Case]
}

final class PenKitTests: XCTestCase {
    static let pen: Pen = try! Pen()
    static let golden: Golden = {
        let url = Bundle.module.url(forResource: "golden", withExtension: "json", subdirectory: "Fixtures")!
        return try! JSONDecoder().decode(Golden.self, from: Data(contentsOf: url))
    }()

    func testModelLoads() throws {
        let pen = Self.pen
        XCTAssertEqual(pen.writers.count, 1193)
        XCTAssertEqual(pen.writerIndex("sam"), 170)
        XCTAssertEqual(pen.model.merges.count, 512)
        XCTAssertEqual([pen.pad, pen.end, pen.word, pen.bos], [522, 523, 524, 525])
    }

    func testRawMatchesPython() {
        let g = Self.golden.raw
        var rng = SeededRNG(seed: 0)
        let start = Date()
        let (tokens, done) = Self.pen.raw(g.text, writer: Self.pen.writerIndex(g.writer)!, rng: &rng)
        print("raw(\"\(g.text)\"): \(tokens.count) tokens in \(String(format: "%.2f", Date().timeIntervalSince(start)))s")
        XCTAssertEqual(tokens, g.tokens)
        XCTAssertEqual(done, g.done)
    }

    func testWriteMatchesPython() {
        let pen = Self.pen
        for c in Self.golden.cases {
            let start = Date()
            let tokens = pen.wordTokens(c.text, writer: pen.writerIndex(c.writer)!)
            print("write(\"\(c.text)\"): \(tokens.count) words in \(String(format: "%.2f", Date().timeIntervalSince(start)))s")
            XCTAssertEqual(tokens, c.tokens, "tokens for \"\(c.text)\"")
            // Decode the Python tokens, so a token mismatch above does not hide a decoding bug.
            let words = c.tokens.map(pen.decode)
            assertClose(words, c.points, "points for \"\(c.text)\"")
            assertClose(layout(words), c.layout, "layout for \"\(c.text)\"")
        }
    }

    func assertClose(_ got: [[PenPoint]], _ want: [[[Double]]], _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(got.count, want.count, "\(what): word count", file: file, line: line)
        var worst = 0.0
        for (g, w) in zip(got, want) {
            XCTAssertEqual(g.count, w.count, "\(what): point count", file: file, line: line)
            for (p, q) in zip(g, w) {
                worst = max(worst, abs(p.x - q[0]), abs(p.y - q[1]))
                XCTAssertEqual(p.down, q[2] == 1, "\(what): pen state", file: file, line: line)
            }
        }
        XCTAssertLessThan(worst, 1e-6, "\(what): largest difference \(worst)", file: file, line: line)
    }
}

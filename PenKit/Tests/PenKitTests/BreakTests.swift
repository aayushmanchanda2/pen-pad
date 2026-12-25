import XCTest
@testable import PenKit

/// Text nobody planned for. Claude writes whatever it likes on the board, so nothing here may crash, hang or put ink nowhere.
final class BreakTests: XCTestCase {
    static let pen: Pen = try! Pen()

    /// One entry per word, empty where the model could not write it. `layout` then leaves that word out.
    private func write(_ text: String, writer: String = "sam") -> [[PenPoint]] {
        let words = Self.pen.write(text, writer: writer)
        let points = layout(words, lineWidth: 16).joined()
        XCTAssertTrue(points.allSatisfy { $0.x.isFinite && $0.y.isFinite }, "a point of \"\(text.prefix(20))\" is not a number")
        for (word, ink) in zip(text.split(whereSeparator: \.isWhitespace), words) where ink.isEmpty {
            print("NOT WRITTEN: \(word.prefix(20))")
        }
        return words
    }

    func testNothingToWrite() {
        XCTAssertEqual(write("").count, 0)
        XCTAssertEqual(write(" \n\t ").count, 0)
    }

    func testOddTextKeepsOneEntryPerWord() {
        for text in ["😀 🧮", "x² ≤ ∑ √2 π", "café naïve", "नमस्ते مرحبا 你好", "a\nb\r\nc", "\u{0} \u{200B}", "<b>hi</b> \"&\""] {
            XCTAssertEqual(write(text).count, text.split(whereSeparator: \.isWhitespace).count, "words in \"\(text)\"")
        }
    }

    func testALongWordDoesNotTakeItsNeighboursWithIt() {
        let words = write("ok " + String(repeating: "w", count: 500) + " ok")
        XCTAssertEqual(words.count, 3)
        XCTAssertFalse(words[0].isEmpty)
        XCTAssertFalse(words[2].isEmpty)
    }

    func testAWriterThatDoesNotExist() {
        XCTAssertFalse(write("hi", writer: "nobody")[0].isEmpty)
    }
}

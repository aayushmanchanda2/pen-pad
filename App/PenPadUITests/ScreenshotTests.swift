import XCTest

/// Drives the app with a mock Claude and saves screenshots. CI copies them to the ci-screenshots branch.
final class ScreenshotTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func save(_ name: String) {
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty {
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            try? shot.pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name + ".png"))
        }
    }

    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest", "-mockClaude"] + extra
        XCUIDevice.shared.orientation = .landscapeLeft
        app.launch()
        return app
    }

    func testLessonTurn() throws {
        let app = launch()
        save("01-boards-empty")
        app.buttons["newBoard"].firstMatch.tap()
        XCTAssertTrue(app.buttons["sendButton"].waitForExistence(timeout: 15))
        sleep(4)
        save("02-board-with-question")
        app.buttons["sendButton"].firstMatch.tap()
        sleep(10)
        save("03-claude-replies")
        XCTAssertFalse(app.otherElements["banner"].exists, "an error banner is showing")
        app.buttons["settingsButton"].firstMatch.tap()
        sleep(2)
        save("04-settings")
    }

    func testTicTacToe() throws {
        let app = launch(["ttt"])
        app.buttons["newBoard"].firstMatch.tap()
        XCTAssertTrue(app.buttons["sendButton"].waitForExistence(timeout: 15))
        sleep(3)
        app.buttons["sendButton"].firstMatch.tap()
        sleep(8)
        save("05-tic-tac-toe")
    }
}

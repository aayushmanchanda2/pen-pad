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

    /// Auto-send is off so the test decides when Claude replies.
    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest", "-mockClaude", "-autoSend", "NO"] + extra
        XCUIDevice.shared.orientation = .landscapeLeft
        app.launch()
        return app
    }

    func testLessonTurn() throws {
        let app = launch()
        sleep(2)
        save("01-boards-empty")
        app.buttons["newBoard"].firstMatch.tap()
        XCTAssertTrue(app.buttons["sendButton"].waitForExistence(timeout: 15))
        sleep(2)
        save("02-blank-board")
        sleep(4)
        save("03-board-with-question")
        app.buttons["sendButton"].firstMatch.tap()
        sleep(10)
        save("04-claude-replies")
        XCTAssertFalse(app.otherElements["banner"].exists, "an error banner is showing")
        app.buttons["settingsButton"].firstMatch.tap()
        sleep(3)
        save("05-settings")
        app.buttons["Done"].firstMatch.tap()
        sleep(1)
        app.buttons["backButton"].firstMatch.tap()
        sleep(3)
        save("06-boards-continue")
    }

    func testTicTacToe() throws {
        let app = launch(["ttt"])
        app.buttons["newBoard"].firstMatch.tap()
        XCTAssertTrue(app.buttons["sendButton"].waitForExistence(timeout: 15))
        sleep(5)
        app.buttons["sendButton"].firstMatch.tap()
        sleep(8)
        save("07-tic-tac-toe")
        app.buttons["timerButton"].firstMatch.tap()
        sleep(2)
        save("08-timer-picker")
        app.buttons["25 minutes"].firstMatch.tap()
        sleep(3)
        save("09-timer-running")
    }
}

import XCTest

/// Plays scripted scenes for marketing footage. Claude writes in hand ip5mm, the most legible PenGPT writer we found, at 56 pt (Settings allows 22 to 64) so the ink reads on video. CI records the simulator screen while each one runs
/// (.github/workflows/footage.yml). Not part of the regular CI run.
final class FootageTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(_ scene: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest", "-mockClaude", "-autoSend", "NO", "-scene", scene, "-hand", "ip5mm", "-inkSize", "56"]
        XCUIDevice.shared.orientation = .landscapeLeft
        app.launch()
        return app
    }

    /// Open a new board, let the question write itself, then send it to Claude.
    private func ask(_ app: XCUIApplication, writing seconds: UInt32 = 9, reply: UInt32 = 14) {
        sleep(2)
        app.buttons["newBoard"].firstMatch.tap()
        XCTAssertTrue(app.buttons["sendButton"].waitForExistence(timeout: 15))
        sleep(seconds)
        app.buttons["sendButton"].firstMatch.tap()
        sleep(reply)
    }

    func testHero() {
        let app = launch("hero")
        ask(app)
    }

    func testLeaves() {
        let app = launch("leaves")
        ask(app, reply: 22)
    }

    func testLesson() {
        let app = launch("lesson")
        ask(app, reply: 24)
        app.buttons["backButton"].firstMatch.tap()
        sleep(4)
    }

    func testTicTacToe() {
        let app = launch("ttt")
        ask(app, writing: 8, reply: 8)
        app.buttons["timerButton"].firstMatch.tap()
        sleep(2)
        app.buttons["25 minutes"].firstMatch.tap()
        sleep(5)
    }
}

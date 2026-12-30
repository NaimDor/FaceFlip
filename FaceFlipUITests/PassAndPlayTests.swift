import XCTest

/// Plays a game through the real screens and saves a screenshot of each one.
final class PassAndPlayTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchArguments = [
            "-AppleLanguages", "(en)", "-AppleLocale", "en_US",
            "-firstPlayerName", "Noa", "-secondPlayerName", "Dan",
        ]
    }

    func testFullGame() {
        // First turn: every card is on screen, and cards flip and restore.
        let first = startNewGame()
        XCTAssertFalse(card("Maya").exists, "The cover must hide the board")
        capture("03-handoff")
        reveal(first)
        XCTAssertTrue(app.staticTexts["\(first)'s turn"].exists)
        for name in ["Noa", "Dan C", "Dan M", "Alexandria", "נועה", "Kai"] {
            XCTAssertTrue(card(name).isHittable, name)
        }
        card("Maya").tap()
        card("Omer").tap()
        card("Kai").tap()
        card("Kai").tap()
        expect("Maya", "Down")
        expect("Omer", "Down")
        expect("Kai", "Up")
        capture("04-turn")
        capturePeek("05-peek")
        XCTAssertFalse(app.staticTexts["Your secret person"].exists)

        // The other player has their own board. A double tap on End turn must
        // not get past the cover.
        app.buttons["End turn"].doubleTap()
        let second = waitForHandoff()
        XCTAssertNotEqual(first, second)
        reveal(second)
        expect("Maya", "Up")
        card("Tom").tap()
        expect("Tom", "Down")

        // Leaving the app brings the cover back.
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertEqual(waitForHandoff(), second)

        // Force-quitting restores the same turn.
        app.terminate()
        app.launch()
        XCTAssertEqual(waitForHandoff(), second)
        reveal(second)
        expect("Tom", "Down")
        expect("Maya", "Up")
        app.buttons["End turn"].tap()
        XCTAssertEqual(waitForHandoff(), first)
        reveal(first)
        expect("Maya", "Down")

        // A guess can be cancelled, then made.
        app.buttons["Guess"].tap()
        card("Yael").tap()
        waitFor(app.alerts["Guess Yael?"])
        capture("06-confirm")
        app.alerts.buttons["Cancel"].tap()
        card("Tom").tap()
        waitFor(app.alerts["Guess Tom?"])
        app.alerts.buttons["Guess"].tap()

        waitFor(app.buttons["Rematch"])
        XCTAssertTrue(app.staticTexts["Noa wins!"].exists || app.staticTexts["Dan wins!"].exists)
        capture("07-result")

        app.buttons["Rematch"].tap()
        reveal(waitForHandoff())
        expect("Maya", "Up")
        expect("Tom", "Up")
        app.buttons["End turn"].tap()
        _ = waitForHandoff()
        app.buttons["Home"].tap()
        waitFor(app.buttons["Continue game"])
    }

    func testEndTurnAfterPeeking() {
        let first = startNewGame()
        reveal(first)
        app.buttons["Hold to peek"].press(forDuration: 1)
        app.buttons["End turn"].tap()
        XCTAssertNotEqual(waitForHandoff(), first)
    }

    func testDoubleTapOnEndTurnStopsAtTheCover() {
        let first = startNewGame()
        reveal(first)
        app.buttons["End turn"].doubleTap()
        XCTAssertNotEqual(waitForHandoff(), first)
    }

    // MARK: Helpers

    /// Starts a new game, even if an earlier test left one in progress.
    private func startNewGame() -> String {
        app.launch()
        if app.buttons["Home"].waitForExistence(timeout: 3) { app.buttons["Home"].tap() }
        let play = app.buttons["Play"]
        let newGame = app.buttons["New game"]
        capture("01-home")
        if play.exists { play.tap() } else { newGame.tap() }
        waitFor(app.buttons["Start"])
        capture("02-setup")
        app.buttons["Start"].tap()
        return waitForHandoff()
    }

    private func card(_ name: String) -> XCUIElement { app.buttons[name] }

    private func waitFor(_ element: XCUIElement, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 15), "\(element)", line: line)
    }

    private func expect(_ name: String, _ value: String, line: UInt = #line) {
        waitFor(card(name), line: line)
        XCTAssertEqual(card(name).value as? String, value, name, line: line)
    }

    /// Waits for the cover and returns the name on it.
    private func waitForHandoff(line: UInt = #line) -> String {
        let cover = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH 'Pass the phone to '")).firstMatch
        waitFor(cover, line: line)
        return cover.label.replacingOccurrences(of: "Pass the phone to ", with: "")
    }

    private func reveal(_ name: String) {
        app.buttons["I'm \(name)"].tap()
        waitFor(app.buttons["End turn"])
    }

    private func capture(_ name: String) {
        Thread.sleep(forTimeInterval: 0.6)
        attach(XCUIScreen.main.screenshot(), name)
    }

    /// `press` blocks, so the screenshot is taken from another thread.
    private func capturePeek(_ name: String) {
        var screenshot: XCUIScreenshot?
        let done = expectation(description: "peek screenshot")
        DispatchQueue.global().asyncAfter(deadline: .now() + 2.5) {
            screenshot = XCUIScreen.main.screenshot()
            done.fulfill()
        }
        app.buttons["Hold to peek"].press(forDuration: 5)
        wait(for: [done], timeout: 10)
        if let screenshot { attach(screenshot, name) }
    }

    private func attach(_ screenshot: XCUIScreenshot, _ name: String) {
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

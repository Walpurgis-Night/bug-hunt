import XCTest

final class LaunchTests: XCTestCase {
    /// アプリが起動し、スタート画面のタイトルが見えること。
    @MainActor
    func testStartScreenAppears() {
        let app = XCUIApplication()
        app.launch()
        let title = app.staticTexts["start.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "バグ探しゲーム")
    }
}

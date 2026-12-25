import XCTest

/// 画面テストで共通に使う準備と確認。
@MainActor
class StageTestCase: XCTestCase {
    var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        app.buttons["start.begin"].tap()
    }

    func expectTitle(_ text: String, line: UInt = #line) {
        let title = app.staticTexts["feedback.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5), line: line)
        XCTAssertEqual(title.label, text, line: line)
    }

    func expectCount(_ count: Int, line: UInt = #line) {
        let label = app.staticTexts["stage.count"]
        XCTAssertTrue(label.waitForExistence(timeout: 5), line: line)
        XCTAssertEqual(label.label, "見つけたバグ \(count)／2", line: line)
    }

    func closeFeedback() { app.buttons["feedback.close"].tap() }

    /// 答えを2つ見て、次のステージへ進む。
    func skipStageByRevealing() {
        for _ in 1...2 {
            app.buttons["stage.reveal"].tap()
            expectTitle("答え")
            closeFeedback()
        }
        app.buttons["stage.next"].tap()
    }
}

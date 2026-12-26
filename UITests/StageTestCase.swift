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

    /// 説明を閉じる。このあとの最初のタップには tapCenter を使う。
    func closeFeedback() { app.buttons["feedback.close"].tap() }

    /// 位置を指定して、中央を押す。説明を閉じた直後のタップに使う。
    /// Macの負荷が高いと、tap() はボタンの左上の角を押し、反応しないことがある（B1）。
    /// 何かに隠れて押せないことは確かめないので、押したあとの画面の変化を必ず確認する。
    func tapCenter(_ element: XCUIElement, line: UInt = #line) {
        // 見えていれば待たない。閉じた直後にすぐ押しても反応するかを見るため。
        XCTAssertTrue(element.exists || element.waitForExistence(timeout: 5), line: line)
        XCTAssertTrue(element.isEnabled, line: line)
        element.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.5)).tap()
    }

    /// 答えを2つ見て、次のステージへ進む。
    func skipStageByRevealing() {
        for _ in 1...2 {
            tapCenter(app.buttons["stage.reveal"])
            expectTitle("答え")
            closeFeedback()
        }
        tapCenter(app.buttons["stage.next"])
    }
}

import XCTest

@MainActor
final class FullGameTests: StageTestCase {
    private func find(_ spots: String...) {
        for spot in spots {
            tapCenter(app.buttons["stage.hunt"])
            app.buttons["spot.\(spot)"].tap()
            expectTitle("正解！")
            closeFeedback()
        }
        tapCenter(app.buttons["stage.next"])
    }

    /// 最初から結果まで通しで遊べる。もう一度始めると、数は0に戻る。
    func testPlayThrough() {
        find("password", "name")
        find("total", "notebook.quantity")
        find("date", "cancel")
        XCTAssertEqual(app.staticTexts["result.count"].label, "見つけたバグ 6／6")

        app.buttons["result.record"].tap()
        XCTAssertTrue(app.staticTexts["制作記録"].waitForExistence(timeout: 5))
        // 作者が選んだ記録がカードで見える。
        XCTAssertTrue(app.staticTexts["record.note"].exists)
        XCTAssertTrue(app.staticTexts["B1　「ここが変！」が反応しなかった"].exists)
        XCTAssertFalse(app.staticTexts["record.empty"].exists)
        app.buttons["record.back"].tap()
        XCTAssertEqual(app.staticTexts["result.count"].label, "見つけたバグ 6／6")

        app.buttons["result.back"].tap()
        app.buttons["start.begin"].tap()
        expectCount(0)
    }
}

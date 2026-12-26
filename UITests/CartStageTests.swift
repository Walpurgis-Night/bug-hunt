import XCTest

@MainActor
final class CartStageTests: StageTestCase {
    override func setUp() async throws {
        try await super.setUp()
        skipStageByRevealing()
        XCTAssertTrue(app.staticTexts["買い物かご"].waitForExistence(timeout: 5))
    }

    private func expect(_ id: String, _ text: String, line: UInt = #line) {
        XCTAssertEqual(app.staticTexts[id].label, text, line: line)
    }

    /// P3とP4を見つけて、次へ進める。
    func testFindBothBugs() {
        expectCount(0)
        // P3：300円＋150円なのに、合計が500円。
        expect("cart.total", "500円")
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.total"].tap()
        expectTitle("正解！")
        closeFeedback()
        expectCount(1)

        // P4：0の次が−1になる。
        tapCenter(app.buttons["cart.notebook.minus"])
        expect("cart.notebook.quantity", "0")
        app.buttons["cart.notebook.minus"].tap()
        expect("cart.notebook.quantity", "-1")
        expect("cart.pen.quantity", "1")
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.notebook.quantity"].tap()
        expectTitle("正解！")
        closeFeedback()
        expectCount(2)

        tapCenter(app.buttons["stage.next"])
        // ステージ3に進み、数え直しになる。
        XCTAssertTrue(app.staticTexts["予約"].waitForExistence(timeout: 5))
        expectCount(0)
    }

    /// 正しい所をタップしても減点されず、探すモードの間は個数が変わらない。
    func testWrongTapsAndHuntMode() {
        app.buttons["stage.hunt"].tap()
        for id in ["spot.notebook.info", "spot.pen.plus", "spot.shipping"] {
            tapCenter(app.buttons[id])
            expectTitle("ここは正しい動きだよ")
            closeFeedback()
        }
        // 「−」と個数の境目をタップしても、P4の正解になる。
        app.buttons["spot.pen.minus"].coordinate(withNormalizedOffset: .init(dx: 1, dy: 0.5))
            .withOffset(.init(dx: 3, dy: 0)).tap()
        expectTitle("正解！")
        closeFeedback()
        expect("cart.pen.quantity", "1")
        expectCount(1)
    }

    /// 個数は10個で止まり、押し続けても超えない。やり直すと最初の個数に戻る。
    func testUpperLimitAndRestart() {
        app.buttons["cart.pen.plus"].press(forDuration: 4)
        expect("cart.pen.quantity", "10")
        XCTAssertFalse(app.buttons["cart.pen.plus"].isEnabled)
        expect("cart.total", "1,850円")
        app.buttons["cart.pen.minus"].tap()
        expect("cart.pen.quantity", "9")
        XCTAssertTrue(app.buttons["cart.pen.plus"].isEnabled)

        skipStageByRevealing()
        skipStageByRevealing()
        app.buttons["result.back"].tap()
        app.buttons["start.begin"].tap()
        skipStageByRevealing()
        expect("cart.pen.quantity", "1")
        expect("cart.total", "500円")
    }
}

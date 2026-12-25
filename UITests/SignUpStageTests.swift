import XCTest

@MainActor
final class SignUpStageTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        app.buttons["start.begin"].tap()
    }

    private func expectTitle(_ text: String, line: UInt = #line) {
        let title = app.staticTexts["feedback.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5), line: line)
        XCTAssertEqual(title.label, text, line: line)
    }

    private func expectCount(_ count: Int, line: UInt = #line) {
        let label = app.staticTexts["stage.count"]
        XCTAssertTrue(label.waitForExistence(timeout: 5), line: line)
        XCTAssertEqual(label.label, "見つけたバグ \(count)／2", line: line)
    }

    /// P1とP2を見つけて、次へ進める。
    func testFindBothBugs() {
        // P1：隠れない入力欄に、パスワードがそのまま入っている。
        XCTAssertEqual(app.textFields["signUp.password"].value as? String, "himitsu123")
        XCTAssertFalse(app.secureTextFields.firstMatch.exists)
        app.buttons["stage.hunt"].tap()
        XCTAssertTrue(app.staticTexts["stage.huntBanner"].exists)
        app.buttons["spot.password"].tap()
        expectTitle("正解！")
        app.buttons["feedback.close"].tap()
        expectCount(1)

        // P2：名前が空のまま登録できてしまう。その表示をタップしても正解になる。
        app.buttons["signUp.register"].tap()
        XCTAssertTrue(app.staticTexts["登録しました"].waitForExistence(timeout: 5))
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.message"].tap()
        expectTitle("正解！")
        app.buttons["feedback.close"].tap()
        expectCount(2)

        app.buttons["stage.next"].tap()
        XCTAssertEqual(app.staticTexts["comingSoon.count"].label, "見つけたバグ：2個")
    }

    /// 正しい所をタップしても減点されず、探すモードの間はボタンが動かない。
    func testWrongTapAndHuntMode() {
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.email"].tap()
        expectTitle("ここは正しい動きだよ")
        app.buttons["feedback.close"].tap()
        app.staticTexts["会員登録"].tap()
        expectTitle("ここは正しい動きだよ")
        app.buttons["feedback.close"].tap()
        // 画面の下のほうの、何もない所
        app.scrollViews.firstMatch.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.95)).tap()
        expectTitle("ここは正しい動きだよ")
        app.buttons["feedback.close"].tap()
        app.buttons["spot.register"].tap()
        expectTitle("正解！")
        app.buttons["feedback.close"].tap()
        XCTAssertFalse(app.staticTexts["登録しました"].exists)
        expectCount(1)

        // 同じバグをもう一度タップすると、見つけたことを伝える。数は増えない。
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.name"].tap()
        expectTitle("このバグはもう見つけたよ")
        app.buttons["feedback.close"].tap()
        app.buttons["stage.hunt"].tap()
        expectCount(1)
    }

    /// 答えを見たバグは数に入らないが、次へは進める。やり直すと数は0に戻る。
    func testRevealAnswers() {
        app.buttons["stage.reveal"].tap()
        expectTitle("答え")
        app.buttons["feedback.close"].tap()
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.password"].tap()
        expectTitle("このバグはもう答えを見たよ")
        app.buttons["feedback.close"].tap()
        app.buttons["stage.reveal"].tap()
        expectTitle("答え")
        app.buttons["feedback.close"].tap()
        expectCount(0)
        app.buttons["stage.next"].tap()
        app.buttons["comingSoon.back"].tap()
        app.buttons["start.begin"].tap()
        expectCount(0)
        XCTAssertTrue(app.buttons["stage.hunt"].exists)
    }

    /// 名前を入れれば正しく登録でき、その表示はバグではない。
    func testValidRegistrationIsNotABug() {
        // 文字の部分ではなく、欄の右下の端をタップしても入力できる。
        app.textFields["signUp.name"].coordinate(withNormalizedOffset: .init(dx: 1, dy: 1))
            .withOffset(.init(dx: 6, dy: 6)).tap()
        app.textFields["signUp.name"].typeText("Hanako")
        app.buttons["signUp.register"].tap()
        XCTAssertTrue(app.staticTexts["登録しました"].waitForExistence(timeout: 5))
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.message"].tap()
        expectTitle("ここは正しい動きだよ")
    }
}

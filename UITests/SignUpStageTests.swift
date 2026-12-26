import XCTest

@MainActor
final class SignUpStageTests: StageTestCase {
    /// P1とP2を見つけて、次へ進める。
    func testFindBothBugs() {
        // P1：隠れない入力欄に、パスワードがそのまま入っている。
        XCTAssertEqual(app.textFields["signUp.password"].value as? String, "himitsu123")
        XCTAssertFalse(app.secureTextFields.firstMatch.exists)
        app.buttons["stage.hunt"].tap()
        XCTAssertTrue(app.staticTexts["stage.huntBanner"].exists)
        app.buttons["spot.password"].tap()
        expectTitle("正解！")
        closeFeedback()
        expectCount(1)

        // P2：名前が空のまま登録できてしまう。その表示をタップしても正解になる。
        tapCenter(app.buttons["signUp.register"])
        XCTAssertTrue(app.staticTexts["登録しました"].waitForExistence(timeout: 5))
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.message"].tap()
        expectTitle("正解！")
        closeFeedback()
        expectCount(2)

        tapCenter(app.buttons["stage.next"])
        // ステージ2に進み、数え直しになる。
        XCTAssertTrue(app.staticTexts["買い物かご"].waitForExistence(timeout: 5))
        expectCount(0)
    }

    /// 正しい所をタップしても減点されず、探すモードの間はボタンが動かない。
    func testWrongTapAndHuntMode() {
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.email"].tap()
        expectTitle("ここは正しい動きだよ")
        closeFeedback()
        tapCenter(app.staticTexts["会員登録"])
        expectTitle("ここは正しい動きだよ")
        closeFeedback()
        // 画面の下のほうの、何もない所
        app.scrollViews.firstMatch.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.95)).tap()
        expectTitle("ここは正しい動きだよ")
        closeFeedback()
        tapCenter(app.buttons["spot.register"])
        expectTitle("正解！")
        closeFeedback()
        XCTAssertFalse(app.staticTexts["登録しました"].exists)
        expectCount(1)

        // 同じバグをもう一度タップすると、見つけたことを伝える。数は増えない。
        tapCenter(app.buttons["stage.hunt"])
        app.buttons["spot.name"].tap()
        expectTitle("このバグはもう見つけたよ")
        closeFeedback()
        tapCenter(app.buttons["stage.hunt"])
        expectCount(1)
    }

    /// 答えを見たバグは数に入らないが、次へは進める。やり直すと数は0に戻る。
    func testRevealAnswers() {
        app.buttons["stage.reveal"].tap()
        expectTitle("答え")
        closeFeedback()
        tapCenter(app.buttons["stage.hunt"])
        app.buttons["spot.password"].tap()
        expectTitle("このバグはもう答えを見たよ")
        closeFeedback()
        tapCenter(app.buttons["stage.reveal"])
        expectTitle("答え")
        closeFeedback()
        expectCount(0)
        tapCenter(app.buttons["stage.next"])
        skipStageByRevealing()
        skipStageByRevealing()
        XCTAssertEqual(app.staticTexts["result.count"].label, "見つけたバグ 0／6")
        app.buttons["result.back"].tap()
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

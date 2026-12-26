import XCTest

@MainActor
final class ReservationStageTests: StageTestCase {
    override func setUp() async throws {
        try await super.setUp()
        skipStageByRevealing()
        skipStageByRevealing()
        XCTAssertTrue(app.staticTexts["予約"].waitForExistence(timeout: 5))
    }

    /// カレンダーで先月の15日を選ぶ。いつテストしても、必ず過去の日付になる。
    private func selectPastDate() {
        app.datePickers["reservation.date"].buttons.firstMatch.tap()
        let previousMonth = app.buttons["DatePicker.PreviousMonth"]
        XCTAssertTrue(previousMonth.waitForExistence(timeout: 5), app.debugDescription)
        previousMonth.tap()
        let day = app.datePickers.buttons.matching(NSPredicate(format: "label CONTAINS '15日'")).firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 5), app.debugDescription)
        day.tap()
        // カレンダーの外をタップして閉じる。
        app.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.95)).tap()
        XCTAssertTrue(previousMonth.waitForNonExistence(timeout: 5))
    }

    /// P5とP6を見つけて、結果画面へ進める。
    func testFindBothBugs() {
        expectCount(0)
        // P5：過去の日付で予約できてしまう。
        selectPastDate()
        app.buttons["reservation.reserve"].tap()
        XCTAssertTrue(app.staticTexts["予約しました"].waitForExistence(timeout: 5))
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.message"].tap()
        expectTitle("正解！")
        XCTAssertEqual(app.staticTexts["feedback.bug"].label, "過ぎた日でも予約できる")
        closeFeedback()
        expectCount(1)

        // P6：キャンセルしたのに「予約しました」と出る。
        tapCenter(app.buttons["reservation.cancel"])
        app.buttons["stage.hunt"].tap()
        app.buttons["spot.message"].tap()
        expectTitle("正解！")
        XCTAssertEqual(app.staticTexts["feedback.bug"].label, "キャンセルしたのに予約される")
        closeFeedback()
        expectCount(2)

        tapCenter(app.buttons["stage.next"])
        XCTAssertEqual(app.staticTexts["result.count"].label, "見つけたバグ 2／6")
    }

    /// 明日の予約は正しい動き。時間の欄も正しい。
    func testValidReservationIsNotABug() {
        app.buttons["reservation.reserve"].tap()
        XCTAssertTrue(app.staticTexts["予約しました"].waitForExistence(timeout: 5))
        app.buttons["stage.hunt"].tap()
        for id in ["spot.message", "spot.time"] {
            tapCenter(app.buttons[id])
            expectTitle("ここは正しい動きだよ")
            closeFeedback()
        }
        tapCenter(app.buttons["spot.cancel"])
        expectTitle("正解！")
        closeFeedback()
        expectCount(1)
    }
}

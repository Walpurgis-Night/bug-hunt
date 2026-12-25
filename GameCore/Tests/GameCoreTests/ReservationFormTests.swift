import Foundation
import Testing
@testable import GameCore

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    return calendar
}()

private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

/// テストの「いま」：2026年12月25日 14時30分
private let now = at(2026, 12, 25, 14, 30)

private func makeForm(now: Date = now, bugs: Set<PlantedBug> = Set(PlantedBug.allCases)) -> ReservationForm {
    ReservationForm(now: now, calendar: calendar, bugs: bugs)
}

@Suite("予約：わざと入れたバグが、決めたとおりに起きる")
struct PlantedReservationBugTests {
    @Test("P5：昨日も、もっと前の日も、選んで「予約する」を押すと「予約しました」と出る", arguments: [
        at(2026, 12, 24), at(2026, 12, 24, 23, 59), at(2026, 11, 15), at(2020, 2, 29),
    ])
    func pastDateIsAccepted(date: Date) {
        var form = makeForm()
        #expect(form.allowsPastDates)
        form.select(date: date, now: now)
        #expect(calendar.isDate(form.date, inSameDayAs: date))
        for _ in 1...3 {
            form.reserve(now: now)
            #expect(form.message?.text == "予約しました")
            #expect(form.messageBug == .p5)
        }
    }

    @Test("P6：どの日付でも「キャンセル」を押すと「予約しました」と出る", arguments: [
        at(2026, 12, 24), at(2026, 12, 25), at(2026, 12, 26),
    ])
    func cancelReserves(date: Date) {
        var form = makeForm()
        form.select(date: date, now: now)
        for _ in 1...3 {
            form.cancel()
            #expect(form.message?.text == "予約しました")
            #expect(form.messageBug == .p6)
        }
    }

    @Test("「予約しました」がどちらのバグかは、直前の操作で決まる")
    func lastActionDecidesBug() {
        var form = makeForm()
        form.select(date: at(2026, 12, 24), now: now)
        form.cancel()
        #expect(form.messageBug == .p6)
        form.reserve(now: now)
        #expect(form.messageBug == .p5)
        form.select(date: at(2026, 12, 26), now: now)
        form.cancel()
        form.reserve(now: now)
        #expect(form.message == .reserved)
        #expect(form.messageBug == nil)
    }

    @Test("バグを外すと、本来の正しい動きになる")
    func withoutBugs() {
        var form = makeForm(bugs: [])
        #expect(!form.allowsPastDates)
        form.select(date: at(2026, 12, 24), now: now)
        #expect(form.date == at(2026, 12, 26))
        form.cancel()
        #expect(form.message?.text == "予約をやめました")
        #expect(form.messageBug == nil)
        // 画面を開いたまま日付が変わり、選んだ日が過去になった場合
        form.reserve(now: at(2026, 12, 27, 9))
        #expect(form.message == .pastDate)
    }
}

@Suite("予約：わざと入れたバグ以外は、正しく動く")
struct CorrectReservationTests {
    @Test("最初は明日の10時。月や年をまたいでも明日になる", arguments: [
        (at(2026, 12, 25, 14, 30), at(2026, 12, 26)),
        (at(2026, 12, 31, 23, 59), at(2027, 1, 1)),
        (at(2028, 2, 28, 0, 0), at(2028, 2, 29)),
    ])
    func startsTomorrow(now: Date, tomorrow: Date) {
        let form = makeForm(now: now)
        #expect(form.date == tomorrow)
        #expect(form.hour == 10)
        #expect(form.message == nil)
    }

    @Test("明日以降の予約は、バグではない")
    func futureReservation() {
        var form = makeForm()
        #expect(form.availableHours(now: now) == Array(10...20))
        form.reserve(now: now)
        #expect(form.message == .reserved)
        #expect(form.messageBug == nil)
    }

    @Test("今日の予約はできる。過ぎた時間は選べず、いちばん早い時間に変わる")
    func today() {
        var form = makeForm()
        form.select(date: now, now: now)
        #expect(form.availableHours(now: now) == Array(15...20))
        #expect(form.hour == 15)
        form.reserve(now: now)
        #expect(form.message == .reserved)
        #expect(form.messageBug == nil)
    }

    @Test("今日の受付が終わる境目", arguments: [
        (at(2026, 12, 25, 9, 59), 10), (at(2026, 12, 25, 10, 0), 11), (at(2026, 12, 25, 19, 59), 20),
    ])
    func firstHourToday(now: Date, hour: Int) {
        var form = makeForm(now: now)
        form.select(date: now, now: now)
        #expect(form.hour == hour)
    }

    @Test("20時を過ぎたら、今日の予約はできない。別の日にすれば選べる", arguments: [
        at(2026, 12, 25, 20, 0), at(2026, 12, 25, 23, 59),
    ])
    func closedToday(now: Date) {
        var form = makeForm(now: now)
        form.select(date: now, now: now)
        #expect(form.availableHours(now: now).isEmpty)
        #expect(form.hour == nil)
        form.reserve(now: now)
        #expect(form.message == .closedToday)
        form.select(date: at(2026, 12, 26), now: now)
        #expect(form.hour == 10)
        #expect(form.message == nil)
    }

    @Test("画面を開いたまま時間が過ぎたら、その時間では予約できない")
    func timePassesWhileOpen() {
        var form = makeForm()
        form.select(date: now, now: now)
        form.reserve(now: at(2026, 12, 25, 15, 1))
        #expect(form.message == .timePassed)
        #expect(form.messageBug == nil)
    }

    @Test("使える時間は、日付を変えてもそのまま残る。選び直すと前の結果は消える")
    func reselecting() {
        var form = makeForm()
        form.select(hour: 18)
        form.reserve(now: now)
        form.select(date: now, now: now)
        #expect(form.hour == 18)
        #expect(form.message == nil)
        form.cancel()
        form.select(hour: 19)
        #expect(form.message == nil)
        #expect(form.messageBug == nil)
    }
}

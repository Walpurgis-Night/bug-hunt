import Foundation

/// 「予約する」「キャンセル」を押したあとに出る表示。
public enum ReservationMessage: Equatable, Sendable {
    case reserved
    case cancelled
    case pastDate
    case closedToday
    case timePassed

    public var text: String {
        switch self {
        case .reserved: "予約しました"
        case .cancelled: "予約をやめました"
        case .pastDate: "過去の日付は選べません"
        case .closedToday: "今日の受付は終わりました"
        case .timePassed: "過ぎた時間は選べません"
        }
    }
}

/// ステージ3 予約の動き。
/// 「いま」は外から渡す。どんな日時でも、同じ結果をテストで確かめられるようにするため。
public struct ReservationForm: Sendable {
    /// 予約できる時間（10時から20時まで、1時間ごと）
    public static let hours = Array(10...20)

    public private(set) var date: Date
    /// 選んでいる時間。今日の受付が終わっているときは nil。
    public private(set) var hour: Int?
    public private(set) var message: ReservationMessage?
    /// いまの表示がバグで出たものなら、そのバグ。「予約しました」はP5とP6の両方で出るため、直前の操作で決める。
    public private(set) var messageBug: PlantedBug?

    private let bugs: Set<PlantedBug>
    private let calendar: Calendar

    /// `bugs` を空にすると、本来の正しい動きになる。
    public init(
        now: Date,
        calendar: Calendar = Calendar(identifier: .gregorian),
        bugs: Set<PlantedBug> = Set(PlantedBug.allCases)
    ) {
        self.bugs = bugs
        self.calendar = calendar
        let today = calendar.startOfDay(for: now)
        date = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        hour = Self.hours.first
    }

    /// P5：本来は、過去の日付を選べない。
    public var allowsPastDates: Bool { bugs.contains(.p5) }

    /// 選べる時間。今日なら、過ぎた時間を除く。
    public func availableHours(now: Date) -> [Int] {
        guard calendar.isDate(date, inSameDayAs: now) else { return Self.hours }
        return Self.hours.filter { hour in
            guard let start = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) else { return false }
            return start > now
        }
    }

    public mutating func select(date newDate: Date, now: Date) {
        guard !calendar.isDate(newDate, inSameDayAs: date) else { return }
        if isPast(newDate, now: now) && !allowsPastDates { return }
        date = calendar.startOfDay(for: newDate)
        let available = availableHours(now: now)
        // 選んでいた時間が使えなければ、いちばん早い時間にする。
        if hour.map(available.contains) != true { hour = available.first }
        clearMessage()
    }

    public mutating func select(hour newHour: Int) {
        guard newHour != hour, Self.hours.contains(newHour) else { return }
        hour = newHour
        clearMessage()
    }

    public mutating func reserve(now: Date) {
        message = validate(now: now)
        messageBug = message == .reserved && isPast(date, now: now) ? .p5 : nil
    }

    public mutating func cancel() {
        // P6：本来は、予約せず「予約をやめました」と出る。
        let isBroken = bugs.contains(.p6)
        message = isBroken ? .reserved : .cancelled
        messageBug = isBroken ? .p6 : nil
    }

    private func validate(now: Date) -> ReservationMessage {
        if isPast(date, now: now) { return allowsPastDates ? .reserved : .pastDate }
        guard let hour else { return .closedToday }
        // 画面を開いたまま時間が過ぎた場合もある。
        return availableHours(now: now).contains(hour) ? .reserved : .timePassed
    }

    private func isPast(_ day: Date, now: Date) -> Bool {
        calendar.startOfDay(for: day) < calendar.startOfDay(for: now)
    }

    /// 選び直したら、前の結果は古いので消す。
    private mutating func clearMessage() {
        message = nil
        messageBug = nil
    }
}

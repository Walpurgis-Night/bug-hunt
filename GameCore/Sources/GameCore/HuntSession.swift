/// 探すモードでタップできる場所。
public enum Spot: Hashable, Sendable {
    case nameField
    case emailField
    case passwordField
    case registerButton
    /// 登録の結果の表示。バグで出たものかどうかで、正解かどうかが変わる。
    case signUpMessage(isPlantedBug: Bool)
    case productInfo(Product)
    case quantity(Product)
    case minusButton(Product)
    case plusButton(Product)
    case shipping
    case total
    case dateField
    case timeField
    case reserveButton
    case cancelButton
    /// 予約の結果の表示。どのバグで出たものかで、正解が変わる。
    case reservationMessage(bug: PlantedBug?)
    /// 見出しや余白など
    case elsewhere

    /// この場所を正解とするバグ。無ければ正しい動き。
    public var bug: PlantedBug? {
        switch self {
        case .passwordField: .p1
        case .nameField, .registerButton, .signUpMessage(isPlantedBug: true): .p2
        case .total: .p3
        case .quantity, .minusButton: .p4
        case .dateField, .reserveButton: .p5
        case .cancelButton: .p6
        case .reservationMessage(let bug): bug
        case .emailField, .signUpMessage(isPlantedBug: false): nil
        case .productInfo, .plusButton, .shipping, .timeField, .elsewhere: nil
        }
    }
}

public enum TapResult: Equatable, Sendable {
    case found(PlantedBug)
    case alreadyFound(PlantedBug)
    /// もう答えを見たバグ
    case alreadyRevealed(PlantedBug)
    case correctBehavior
}

/// どのバグを見つけ、どのバグの答えを見たかの記録。
public struct HuntSession: Sendable {
    public private(set) var found: Set<PlantedBug> = []
    /// 答えを見たバグ。見つけた数には入れない。
    public private(set) var revealed: Set<PlantedBug> = []

    public init() {}

    public mutating func tap(_ spot: Spot) -> TapResult {
        guard let bug = spot.bug else { return .correctBehavior }
        if found.contains(bug) { return .alreadyFound(bug) }
        if revealed.contains(bug) { return .alreadyRevealed(bug) }
        found.insert(bug)
        return .found(bug)
    }

    /// まだ見つけていないバグの答えを1つ見せる。残っていなければ nil。
    public mutating func revealNext(in stage: Stage) -> PlantedBug? {
        guard let bug = stage.bugs.first(where: { !isDone($0) }) else { return nil }
        revealed.insert(bug)
        return bug
    }

    public func foundCount(in stage: Stage) -> Int {
        stage.bugs.filter(found.contains).count
    }

    public func isFound(_ bug: PlantedBug) -> Bool { found.contains(bug) }

    public func isCleared(_ stage: Stage) -> Bool {
        stage.bugs.allSatisfy(isDone)
    }

    private func isDone(_ bug: PlantedBug) -> Bool {
        found.contains(bug) || revealed.contains(bug)
    }
}

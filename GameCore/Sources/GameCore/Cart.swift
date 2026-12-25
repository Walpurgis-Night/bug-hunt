import Foundation

/// ステージ2 買い物かごで売っている商品。
public enum Product: String, CaseIterable, Sendable {
    case notebook
    case pen

    public var name: String {
        switch self {
        case .notebook: "ノート"
        case .pen: "ペン"
        }
    }

    public var price: Int {
        switch self {
        case .notebook: 300
        case .pen: 150
        }
    }
}

/// ステージ2 買い物かごの動き。
public struct Cart: Sendable {
    public static let maxQuantity = 10

    private var quantities: [Product: Int] = [.notebook: 1, .pen: 1]
    private let bugs: Set<PlantedBug>

    /// `bugs` を空にすると、本来の正しい動きになる。
    public init(bugs: Set<PlantedBug> = Set(PlantedBug.allCases)) {
        self.bugs = bugs
    }

    public func quantity(of product: Product) -> Int {
        quantities[product, default: 0]
    }

    public func canIncrease(_ product: Product) -> Bool {
        quantity(of: product) < Self.maxQuantity
    }

    public mutating func increase(_ product: Product) {
        guard canIncrease(product) else { return }
        quantities[product, default: 0] += 1
    }

    public mutating func decrease(_ product: Product) {
        // P4：本来は、0で止まる。
        if quantity(of: product) <= 0 && !bugs.contains(.p4) { return }
        quantities[product, default: 0] -= 1
    }

    public var total: Int {
        let sum = Product.allCases.reduce(0) { $0 + $1.price * quantity(of: $1) }
        // P3：本来は、商品の金額の合計と同じ。
        return bugs.contains(.p3) ? sum + 50 : sum
    }

    public var totalText: String { Self.yen(total) }

    /// 「4,550円」のように、3けたごとに区切る。
    public static func yen(_ amount: Int) -> String {
        amount.formatted(.number.locale(Locale(identifier: "ja_JP"))) + "円"
    }
}

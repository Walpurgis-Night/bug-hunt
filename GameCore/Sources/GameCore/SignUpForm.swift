import Foundation

/// 「登録する」を押したあとに出る表示。
public enum SignUpMessage: Equatable, Sendable {
    case registered
    case nameRequired
    case emailRequired
    case emailInvalid
    case passwordRequired

    public var text: String {
        switch self {
        case .registered: "登録しました"
        case .nameRequired: "名前を入力してください"
        case .emailRequired: "メールを入力してください"
        case .emailInvalid: "メールの形が正しくありません"
        case .passwordRequired: "パスワードを入力してください"
        }
    }
}

/// ステージ1 会員登録の動き。
public struct SignUpForm: Sendable {
    public var name = "" { didSet { clearMessage(if: name != oldValue) } }
    public var email = "sample@example.com" { didSet { clearMessage(if: email != oldValue) } }
    public var password = "himitsu123" { didSet { clearMessage(if: password != oldValue) } }
    public private(set) var message: SignUpMessage?

    private let bugs: Set<PlantedBug>

    /// `bugs` を空にすると、本来の正しい動きになる。
    public init(bugs: Set<PlantedBug> = Set(PlantedBug.allCases)) {
        self.bugs = bugs
    }

    /// P1：本来は隠す。
    public var hidesPassword: Bool { !bugs.contains(.p1) }

    /// いまの「登録しました」が、P2のバグで出たものか。
    public var messageIsPlantedBug: Bool {
        message == .registered && Self.isBlank(name)
    }

    public mutating func submit() {
        message = validate()
    }

    private func validate() -> SignUpMessage {
        // P2：本来は、名前が空なら登録できない。
        if Self.isBlank(name) && !bugs.contains(.p2) { return .nameRequired }
        if Self.isBlank(email) { return .emailRequired }
        if !Self.looksLikeEmail(email) { return .emailInvalid }
        if Self.isBlank(password) { return .passwordRequired }
        return .registered
    }

    /// 入力を直したら、前の結果は古いので消す。
    private mutating func clearMessage(if changed: Bool) {
        if changed { message = nil }
    }

    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static func looksLikeEmail(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .wholeMatch(of: /[^@\s]+@[^@\s.]+(\.[^@\s.]+)+/) != nil
    }
}

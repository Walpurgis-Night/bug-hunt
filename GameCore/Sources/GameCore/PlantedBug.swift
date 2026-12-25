/// 遊びのために、わざと入れたバグ。一覧は docs/planted-bugs.md。
/// ここに無いおかしな動きは、すべて本物の不具合として扱う。
public enum PlantedBug: String, CaseIterable, Sendable {
    /// パスワードの文字がそのまま見える
    case p1
    /// 名前が空でも登録できる
    case p2

    public var stage: Stage {
        switch self {
        case .p1, .p2: .signUp
        }
    }

    public var title: String {
        switch self {
        case .p1: "パスワードが丸見え"
        case .p2: "名前が空でも登録できる"
        }
    }

    public var whyItMatters: String {
        switch self {
        case .p1: "画面をのぞいた人に、パスワードを知られてしまいます。本当は「●」で隠します。"
        case .p2: "だれの登録かわからなくなります。本当は「名前を入力してください」と出て、登録できません。"
        }
    }

    public var howToFind: String {
        switch self {
        case .p1: "人に見られて困る文字が、そのまま出ていないかを見ます。"
        case .p2: "入力欄を空のままにして、ボタンを押してみます。"
        }
    }
}

public enum Stage: CaseIterable, Sendable {
    case signUp

    public var bugs: [PlantedBug] {
        PlantedBug.allCases.filter { $0.stage == self }
    }
}

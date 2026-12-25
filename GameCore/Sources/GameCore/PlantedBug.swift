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
        case .p1: "近くの人に、ひみつのパスワードを見られちゃうよ。本当は「●」でかくすのが正しい動き。"
        case .p2: "名前がないと、だれが登録したのかわからないよ。本当は「名前を入力してください」と出て、登録できないのが正しい動き。"
        }
    }

    public var howToFind: String {
        switch self {
        case .p1: "人に見られたら困るものが、そのまま出ていないか見てみよう。"
        case .p2: "わざと何も書かずに、ボタンを押してみよう。"
        }
    }
}

public enum Stage: CaseIterable, Sendable {
    case signUp

    public var bugs: [PlantedBug] {
        PlantedBug.allCases.filter { $0.stage == self }
    }
}

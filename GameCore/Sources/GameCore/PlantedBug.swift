/// 遊びのために、わざと入れたバグ。一覧は docs/planted-bugs.md。
/// ここに無いおかしな動きは、すべて本物の不具合として扱う。
public enum PlantedBug: String, CaseIterable, Sendable {
    /// パスワードの文字がそのまま見える
    case p1
    /// 名前が空でも登録できる
    case p2
    /// 合計がいつも50円多い
    case p3
    /// 個数が0より小さくなる
    case p4
    /// 過去の日付で予約できる
    case p5
    /// キャンセルしたのに予約される
    case p6

    public var stage: Stage {
        switch self {
        case .p1, .p2: .signUp
        case .p3, .p4: .cart
        case .p5, .p6: .reservation
        }
    }

    public var title: String {
        switch self {
        case .p1: "パスワードが丸見え"
        case .p2: "名前が空でも登録できる"
        case .p3: "合計が50円多い"
        case .p4: "個数が0より小さくなる"
        case .p5: "過ぎた日でも予約できる"
        case .p6: "キャンセルしたのに予約される"
        }
    }

    public var whyItMatters: String {
        switch self {
        case .p1: "近くの人に、ひみつのパスワードを見られちゃうよ。本当は「●」でかくすのが正しい動き。"
        case .p2: "名前がないと、だれが登録したのかわからないよ。本当は「名前を入力してください」と出て、登録できないのが正しい動き。"
        case .p3: "このままだと、お金を多くはらうことになっちゃうよ。本当は、商品の金額をたした数と同じになるのが正しい動き。"
        case .p4: "「−1個」の買い物なんて、できないよね。本当は、0で止まるのが正しい動き。"
        case .p5: "もう終わった日に行くことは、できないよね。本当は、過ぎた日は選べないのが正しい動き。"
        case .p6: "やめたつもりなのに、予約が入っちゃうよ。本当は、予約しないで「予約をやめました」と出るのが正しい動き。"
        }
    }

    public var howToFind: String {
        switch self {
        case .p1: "人に見られたら困るものが、そのまま出ていないか見てみよう。"
        case .p2: "わざと何も書かずに、ボタンを押してみよう。"
        case .p3: "商品の金額を自分でたして、合計とくらべてみよう。"
        case .p4: "「−」を何回も押して、どこまでへるか見てみよう。"
        case .p5: "昨日や、もっと前の日を選んで、予約してみよう。"
        case .p6: "「予約する」だけでなく、「キャンセル」も押してみよう。"
        }
    }
}

public enum Stage: CaseIterable, Sendable {
    case signUp
    case cart
    case reservation

    public var bugs: [PlantedBug] {
        PlantedBug.allCases.filter { $0.stage == self }
    }
}

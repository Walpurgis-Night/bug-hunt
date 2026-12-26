/// 開発中に見つけた本物の不具合の記録。元の記録は docs/bug-log.md。
public struct BugRecord: Identifiable, Equatable, Sendable {
    /// docs/bug-log.md の番号（B1、B2…）
    public let id: String
    public let title: String
    public let problem: String
    public let cause: String
    public let fix: String

    public init(id: String, title: String, problem: String, cause: String, fix: String) {
        self.id = id
        self.title = title
        self.problem = problem
        self.cause = cause
        self.fix = fix
    }

    public static let maxFeatured = 3

    /// 「制作記録」の画面に載せる記録。作者が選んだものだけを、最大3件入れる。
    public static let featured: [BugRecord] = [
        BugRecord(
            id: "B1",
            title: "「ここが変！」が反応しなかった",
            problem: "自動テストで、「ここが変！」を押しても1回だけ反応しなかった。（見つけたのはAI）",
            cause: "アプリではなく、テストのまちがい。パソコンがいそがしいと、ボタンの真ん中ではなく、外側の角を押していた。",
            fix: "説明を閉じたすぐあとは、テストがボタンの真ん中を押すようにした。"
        ),
    ]
}

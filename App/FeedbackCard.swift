import GameCore
import SwiftUI

/// タップの結果や答えを見せるカード
struct FeedbackCard: View {
    let feedback: GameModel.Feedback
    let close: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                Text(title)
                    .font(.title2.bold())
                    .accessibilityIdentifier("feedback.title")
                if let bug { explanation(of: bug) }
                Button(action: close) {
                    Text("OK").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("feedback.close")
            }
            .padding(20)
            .background(Color(.systemBackground), in: .rect(cornerRadius: 20))
            .padding(24)
        }
        .accessibilityAddTraits(.isModal)
    }

    private var title: String {
        switch feedback {
        case .found: "正解！"
        case .alreadyFound: "このバグはもう見つけたよ"
        case .alreadyRevealed: "このバグはもう答えを見たよ"
        case .correctBehavior: "ここは正しい動きだよ"
        case .answer: "答え"
        }
    }

    /// 説明を付けるバグ。見つけたときと、答えを見たときだけ。
    private var bug: PlantedBug? {
        switch feedback {
        case .found(let bug), .answer(let bug): bug
        case .alreadyFound, .alreadyRevealed, .correctBehavior: nil
        }
    }

    @ViewBuilder private func explanation(of bug: PlantedBug) -> some View {
        Text(bug.title)
            .font(.headline)
            .accessibilityIdentifier("feedback.bug")
        VStack(alignment: .leading, spacing: 4) {
            Text("どうしてダメなの？").font(.subheadline.bold()).foregroundStyle(.secondary)
            Text(bug.whyItMatters)
        }
        VStack(alignment: .leading, spacing: 4) {
            Text("見つけるコツ").font(.subheadline.bold()).foregroundStyle(.secondary)
            Text(bug.howToFind)
        }
    }
}

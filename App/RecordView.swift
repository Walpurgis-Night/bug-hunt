import GameCore
import SwiftUI

/// 制作記録。開発中に見つけた本物の不具合を見せる。
struct RecordView: View {
    @Environment(GameModel.self) private var game
    private let records = BugRecord.featured

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("制作記録").font(.largeTitle.bold())
                    if records.isEmpty {
                        emptyMessage
                    } else {
                        Text("これはわざと入れたバグではなく、開発中に見つけた本物の不具合です。")
                            .accessibilityIdentifier("record.note")
                        ForEach(records, content: card)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: game.showResult) {
                Text("結果にもどる").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("record.back")
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
        }
    }

    private var emptyMessage: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今回は見つかりませんでした")
                .font(.headline)
                .accessibilityIdentifier("record.empty")
            Text("ここには、わざと入れたバグではなく、開発中に見つけた本物の不具合をのせます。")
                .foregroundStyle(.secondary)
        }
    }

    private func card(_ record: BugRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(record.id)　\(record.title)").font(.headline)
            section("問題", record.problem)
            arrow
            section("原因", record.cause)
            arrow
            section("直した内容", record.fix)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("record.\(record.id)")
    }

    private func section(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.bold()).foregroundStyle(.secondary)
            Text(text)
        }
    }

    private var arrow: some View {
        Image(systemName: "arrow.down")
            .foregroundStyle(.orange)
            .accessibilityHidden(true)
    }
}

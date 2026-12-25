import GameCore
import SwiftUI

/// 結果画面
struct ResultView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("ゲームクリア！").font(.largeTitle.bold())
                        Text("見つけたバグ \(game.session.found.count)／\(PlantedBug.allCases.count)")
                            .font(.title2.bold())
                            .accessibilityIdentifier("result.count")
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(PlantedBug.allCases, id: \.self, content: row)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            VStack(spacing: 8) {
                Button(action: game.showRecord) {
                    Text("制作記録を見る").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("result.record")
                Button("最初にもどる", action: game.backToStart)
                    .accessibilityIdentifier("result.back")
            }
            .controlSize(.large)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
        }
    }

    private func row(_ bug: PlantedBug) -> some View {
        let isFound = game.session.isFound(bug)
        return HStack(spacing: 10) {
            Image(systemName: isFound ? "checkmark.circle.fill" : "eye")
                .foregroundStyle(isFound ? .green : .secondary)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(bug.title)
            Spacer()
            Text(isFound ? "見つけた" : "答えを見た")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("result.\(bug.rawValue)")
    }
}

/// 制作記録ができるまでの仮の画面
struct RecordPlaceholderView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        VStack(spacing: 24) {
            Text("制作記録").font(.title.bold())
            Text("制作記録は準備中です。")
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("record.placeholder")
            Button("結果にもどる", action: game.showResult)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("record.back")
        }
        .padding(24)
    }
}

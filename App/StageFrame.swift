import GameCore
import SwiftUI

/// どのステージでも共通の外枠。見つけた数、探すモードの見た目、下のボタン、説明カードを受け持つ。
struct StageFrame<Content: View>: View {
    @Environment(GameModel.self) private var game
    let stage: Stage
    let number: Int
    let onNext: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                content
                    .padding(20)
                    .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(.orange.opacity(game.isHunting ? 0.12 : 0))
            .contentShape(.rect)
            // 見出しや余白をタップしたときも、必ず返事が出るようにする。
            .gesture(
                TapGesture().onEnded { game.tap(.elsewhere) },
                including: game.isHunting ? .all : .subviews
            )
            footer
        }
        .overlay {
            if game.isHunting {
                Rectangle()
                    .strokeBorder(.orange, lineWidth: 6)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .accessibilityHidden(game.feedback != nil)
        .overlay {
            if let feedback = game.feedback {
                FeedbackCard(feedback: feedback, close: game.closeFeedback)
            }
        }
    }

    private var header: some View {
        Group {
            if game.isHunting {
                Text("おかしい所をタップ")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .accessibilityIdentifier("stage.huntBanner")
            } else {
                HStack {
                    Text("ステージ\(number)").font(.headline)
                    Spacer()
                    Text("見つけたバグ \(game.session.foundCount(in: stage))／\(stage.bugs.count)")
                        .accessibilityIdentifier("stage.count")
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 28)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(game.isHunting ? AnyShapeStyle(.orange) : AnyShapeStyle(.bar))
    }

    private var footer: some View {
        VStack(spacing: 8) {
            if game.session.isCleared(stage) {
                Button(action: onNext) {
                    Text("次へ").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("stage.next")
            } else {
                Button(action: game.toggleHunting) {
                    Text(game.isHunting ? "やめて画面にもどる" : "ここが変！")
                        .bold()
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .accessibilityIdentifier("stage.hunt")
                Button("答えを見る") { game.revealAnswer(in: stage) }
                    .accessibilityIdentifier("stage.reveal")
            }
        }
        .controlSize(.large)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }
}

extension View {
    /// 探すモードでは元の操作を止め、タップした場所の判定だけを行う。
    func huntSpot(_ spot: Spot, id: String, label: String) -> some View {
        modifier(HuntSpot(spot: spot, id: id, label: label))
    }
}

private struct HuntSpot: ViewModifier {
    @Environment(GameModel.self) private var game
    let spot: Spot
    let id: String
    let label: String

    func body(content: Content) -> some View {
        content
            .allowsHitTesting(!game.isHunting)
            .accessibilityHidden(game.isHunting)
            .overlay {
                if game.isHunting {
                    Button { game.tap(spot) } label: {
                        Color.clear.contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(label)
                    .accessibilityIdentifier("spot.\(id)")
                }
            }
    }
}

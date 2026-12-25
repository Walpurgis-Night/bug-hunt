import SwiftUI

/// スタート画面
struct StartView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "ladybug.fill")
                .font(.system(size: 72))
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            Text("バグ探しゲーム")
                .font(.largeTitle.bold())
                .accessibilityIdentifier("start.title")
            Text("このアプリには、まちがい「バグ」が\nかくれているよ。見つけられるかな？\n\n「ここが変！」を押して、\n変な所をタップしてね。")
                .multilineTextAlignment(.center)
            Spacer()
            Button(action: game.startGame) {
                Text("はじめる").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("start.begin")
        }
        .padding(24)
    }
}

/// ステージ2ができるまでの仮の画面
struct ComingSoonView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        VStack(spacing: 24) {
            Text("ステージ1 クリア！").font(.title.bold())
            Text("見つけたバグ：\(game.session.foundCount(in: .signUp))個")
                .accessibilityIdentifier("comingSoon.count")
            Text("ステージ2は準備中です。").foregroundStyle(.secondary)
            Button("最初にもどる", action: game.backToStart)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("comingSoon.back")
        }
        .padding(24)
    }
}

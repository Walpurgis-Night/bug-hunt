import SwiftUI

/// スタート画面。いまは起動を確かめるためのタイトルだけを置いている。
struct StartView: View {
    var body: some View {
        Text("バグ探しゲーム")
            .font(.largeTitle.bold())
            .accessibilityIdentifier("start.title")
    }
}

#Preview {
    StartView()
}

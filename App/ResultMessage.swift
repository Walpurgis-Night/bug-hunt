import SwiftUI

/// ボタンを押した結果の表示
struct ResultMessage: View {
    let text: String
    let succeeded: Bool

    var body: some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: succeeded ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(succeeded ? .green : .red)
        }
        .bold()
        .frame(maxWidth: .infinity, minHeight: 44)
    }
}

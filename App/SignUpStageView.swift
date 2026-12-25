import GameCore
import SwiftUI

/// ステージ1 会員登録
struct SignUpStageView: View {
    private enum Field { case name, email, password }

    @Environment(GameModel.self) private var game
    @FocusState private var focus: Field?

    var body: some View {
        @Bindable var game = game
        StageFrame(stage: .signUp, number: 1, onNext: game.finishSignUp) {
            VStack(alignment: .leading, spacing: 20) {
                Text("会員登録").font(.title.bold())

                field("名前", .name) {
                    TextField("例：山田 花子", text: $game.signUp.name)
                        .focused($focus, equals: .name)
                        .accessibilityIdentifier("signUp.name")
                }
                .huntSpot(.nameField, id: "name", label: "名前の欄")

                field("メール", .email) {
                    TextField("メール", text: $game.signUp.email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .email)
                        .accessibilityIdentifier("signUp.email")
                }
                .huntSpot(.emailField, id: "email", label: "メールの欄")

                field("パスワード", .password) {
                    passwordInput($game.signUp.password)
                        .focused($focus, equals: .password)
                        .accessibilityIdentifier("signUp.password")
                }
                .huntSpot(.passwordField, id: "password", label: "パスワードの欄")

                Button {
                    focus = nil
                    game.signUp.submit()
                } label: {
                    Text("登録する").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("signUp.register")
                .huntSpot(.registerButton, id: "register", label: "登録するボタン")

                if let message = game.signUp.message {
                    let succeeded = message == .registered
                    Label {
                        Text(message.text)
                    } icon: {
                        Image(systemName: succeeded ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(succeeded ? .green : .red)
                    }
                        .bold()
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .accessibilityIdentifier("signUp.message")
                        .huntSpot(
                            .signUpMessage(isPlantedBug: game.signUp.messageIsPlantedBug),
                            id: "message",
                            label: message.text
                        )
                }
            }
            .submitLabel(.done)
        }
        .onChange(of: game.isHunting) { focus = nil }
        .onChange(of: game.feedback) { focus = nil }
    }

    private func field(_ title: String, _ target: Field, @ViewBuilder input: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.bold())
            input()
                .padding(12)
                .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 10))
                // 文字のない端をタップしても入力を始められるようにする。
                .onTapGesture { focus = target }
        }
    }

    @ViewBuilder private func passwordInput(_ text: Binding<String>) -> some View {
        if game.signUp.hidesPassword {
            SecureField("パスワード", text: text)
        } else {
            TextField("パスワード", text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }
}

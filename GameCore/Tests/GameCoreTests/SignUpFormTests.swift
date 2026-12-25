import Testing
@testable import GameCore

@Suite("わざと入れたバグが、決めたとおりに起きる")
struct PlantedSignUpBugTests {
    @Test("P1：パスワードが隠れない")
    func passwordIsVisible() {
        #expect(SignUpForm().hidesPassword == false)
    }

    @Test("P2：名前が空でも、空白だけでも「登録しました」と出る", arguments: ["", " ", "　"])
    func emptyNameIsAccepted(name: String) {
        var form = SignUpForm()
        form.name = name
        for _ in 1...3 {
            form.submit()
            #expect(form.message?.text == "登録しました")
            #expect(form.messageIsPlantedBug)
        }
    }

    @Test("バグを外すと、本来の正しい動きになる")
    func withoutBugs() {
        var form = SignUpForm(bugs: [])
        #expect(form.hidesPassword)
        form.submit()
        #expect(form.message?.text == "名前を入力してください")
    }
}

@Suite("わざと入れたバグ以外は、正しく動く")
struct CorrectSignUpTests {
    private func submitted(name: String = "山田", email: String = "a@example.com", password: String = "pw") -> SignUpForm {
        var form = SignUpForm()
        form.name = name
        form.email = email
        form.password = password
        form.submit()
        return form
    }

    @Test("最初は、名前が空、メールとパスワードは見本入り")
    func initialValues() {
        let form = SignUpForm()
        #expect(form.name.isEmpty)
        #expect(!form.email.isEmpty)
        #expect(!form.password.isEmpty)
        #expect(form.message == nil)
    }

    @Test("すべて入力すれば登録でき、これはバグではない")
    func validInput() {
        let form = submitted()
        #expect(form.message == .registered)
        #expect(!form.messageIsPlantedBug)
    }

    @Test("メールが空なら、名前の有無に関係なく登録できない", arguments: ["", "山田"], ["", " "])
    func emptyEmail(name: String, email: String) {
        #expect(submitted(name: name, email: email).message == .emailRequired)
    }

    @Test("メールの形がおかしければ登録できない", arguments: ["abc", "a@", "@b.jp", "a@b", "a@@b.jp", "a@b.", "a b@c.jp"])
    func invalidEmail(email: String) {
        #expect(submitted(email: email).message == .emailInvalid)
    }

    @Test("正しい形のメールは登録できる", arguments: ["a@b.jp", "a.b+c@mail.example.co.jp", " a@b.jp "])
    func validEmail(email: String) {
        #expect(submitted(email: email).message == .registered)
    }

    @Test("パスワードが空なら登録できない")
    func emptyPassword() {
        #expect(submitted(password: "").message == .passwordRequired)
    }

    @Test("入力を直すと、前の結果は消える")
    func editingClearsMessage() {
        var form = submitted()
        form.name = "佐藤"
        #expect(form.message == nil)
    }
}

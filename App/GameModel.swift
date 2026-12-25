import GameCore
import Observation

/// 画面の移り変わりと、探すモードの状態。判定や数え方は GameCore にまとめている。
@MainActor @Observable
final class GameModel {
    enum Screen { case start, signUp, cart, reservation, result, record }

    /// 画面の中央に出す説明。
    enum Feedback: Equatable {
        case found(PlantedBug)
        case alreadyFound
        case alreadyRevealed
        case correctBehavior
        case answer(PlantedBug)
    }

    private(set) var screen = Screen.start
    private(set) var session = HuntSession()
    private(set) var isHunting = false
    private(set) var feedback: Feedback?
    var signUp = SignUpForm()
    var cart = Cart()
    var reservation = ReservationForm(now: .now)

    func startGame() {
        session = HuntSession()
        signUp = SignUpForm()
        cart = Cart()
        isHunting = false
        feedback = nil
        screen = .signUp
    }

    func backToStart() { screen = .start }

    func finishSignUp() { move(to: .cart) }

    func finishCart() {
        // 「明日」がずれないよう、予約の画面を開くときに作る。
        reservation = ReservationForm(now: .now)
        move(to: .reservation)
    }

    func finishReservation() { move(to: .result) }

    func showRecord() { screen = .record }

    func showResult() { screen = .result }

    private func move(to next: Screen) {
        isHunting = false
        screen = next
    }

    func toggleHunting() { isHunting.toggle() }

    func tap(_ spot: Spot) {
        switch session.tap(spot) {
        case .found(let bug):
            feedback = .found(bug)
            isHunting = false
        case .alreadyFound: feedback = .alreadyFound
        case .alreadyRevealed: feedback = .alreadyRevealed
        case .correctBehavior: feedback = .correctBehavior
        }
    }

    func revealAnswer(in stage: Stage) {
        guard let bug = session.revealNext(in: stage) else { return }
        isHunting = false
        feedback = .answer(bug)
    }

    func closeFeedback() { feedback = nil }
}

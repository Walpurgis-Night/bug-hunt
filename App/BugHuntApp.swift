import SwiftUI

@main
struct BugHuntApp: App {
    @State private var game = GameModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(game)
        }
    }
}

struct RootView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        switch game.screen {
        case .start: StartView()
        case .signUp: SignUpStageView()
        case .cart: CartStageView()
        case .reservation: ReservationStageView()
        case .result: ResultView()
        case .record: RecordPlaceholderView()
        }
    }
}

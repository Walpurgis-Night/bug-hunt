import Testing
@testable import GameCore

@Suite("探すモードの正解判定と数え方")
struct HuntSessionTests {
    @Test("正解の場所", arguments: [
        (Spot.passwordField, PlantedBug.p1),
        (.nameField, .p2),
        (.registerButton, .p2),
        (.signUpMessage(isPlantedBug: true), .p2),
    ])
    func correctSpots(spot: Spot, bug: PlantedBug) {
        var session = HuntSession()
        #expect(session.tap(spot) == .found(bug))
        #expect(session.found == [bug])
    }

    @Test("正しい動きの場所は、何度押しても数に影響しない", arguments: [
        Spot.emailField, .signUpMessage(isPlantedBug: false), .elsewhere,
    ])
    func wrongSpots(spot: Spot) {
        var session = HuntSession()
        #expect(session.tap(spot) == .correctBehavior)
        #expect(session.tap(spot) == .correctBehavior)
        #expect(session.foundCount(in: .signUp) == 0)
    }

    @Test("同じバグを別の場所から2回見つけても、1個と数える")
    func sameBugCountsOnce() {
        var session = HuntSession()
        _ = session.tap(.nameField)
        #expect(session.tap(.registerButton) == .alreadyFound(.p2))
        #expect(session.foundCount(in: .signUp) == 1)
        #expect(!session.isCleared(.signUp))
    }

    @Test("2個とも見つけると、次へ進める")
    func clearedByFinding() {
        var session = HuntSession()
        _ = session.tap(.passwordField)
        _ = session.tap(.nameField)
        #expect(session.foundCount(in: .signUp) == 2)
        #expect(session.isCleared(.signUp))
        #expect(session.revealNext(in: .signUp) == nil)
    }

    @Test("答えは1つずつ出て、見つけた数に入らない。そのあとタップしても増えない")
    func revealing() {
        var session = HuntSession()
        #expect(session.revealNext(in: .signUp) == .p1)
        #expect(!session.isCleared(.signUp))
        #expect(session.revealNext(in: .signUp) == .p2)
        #expect(session.isCleared(.signUp))
        #expect(session.tap(.passwordField) == .alreadyRevealed(.p1))
        #expect(session.foundCount(in: .signUp) == 0)
    }

    @Test("見つけたバグの答えは飛ばす")
    func revealSkipsFound() {
        var session = HuntSession()
        _ = session.tap(.passwordField)
        #expect(session.revealNext(in: .signUp) == .p2)
        #expect(session.foundCount(in: .signUp) == 1)
    }

    @Test("どのステージにもバグが2個あり、説明が空でない")
    func bugTexts() {
        for stage in Stage.allCases { #expect(stage.bugs.count == 2) }
        for bug in PlantedBug.allCases {
            #expect(!bug.title.isEmpty && !bug.whyItMatters.isEmpty && !bug.howToFind.isEmpty)
        }
    }
}

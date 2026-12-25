import Testing
@testable import GameCore

private func press(_ times: Int, _ action: () -> Void) {
    for _ in 0..<times { action() }
}

@Suite("買い物かご：わざと入れたバグが、決めたとおりに起きる")
struct PlantedCartBugTests {
    @Test("P3：最初の合計は、450円ではなく500円")
    func initialTotal() {
        #expect(Cart().total == 500)
        #expect(Cart().totalText == "500円")
    }

    @Test("P3：個数をどう変えても、合計はいつも50円多い", arguments: 0...10, 0...10)
    func totalIsAlways50More(notebooks: Int, pens: Int) {
        var cart = Cart()
        cart.set(.notebook, to: notebooks)
        cart.set(.pen, to: pens)
        #expect(cart.total == 300 * notebooks + 150 * pens + 50)
    }

    @Test("P4：0の次は−1になり、その先も1ずつ減る。もう一方の商品は変わらない", arguments: Product.allCases)
    func quantityGoesNegative(product: Product) {
        var cart = Cart()
        var seen: [Int] = []
        press(4) { cart.decrease(product); seen.append(cart.quantity(of: product)) }
        #expect(seen == [0, -1, -2, -3])
        let other: Product = product == .pen ? .notebook : .pen
        #expect(cart.quantity(of: other) == 1)
        // 合計も合わせて減り、P3の50円は加わったまま。
        #expect(cart.total == product.price * -3 + other.price + 50)
    }

    @Test("P4：−1からでも「＋」で元に戻せる")
    func recoversFromNegative() {
        var cart = Cart()
        press(3) { cart.decrease(.pen) }
        press(3) { cart.increase(.pen) }
        #expect(cart.quantity(of: .pen) == 1)
        #expect(cart.total == 500)
    }

    @Test("バグを外すと、本来の正しい動きになる")
    func withoutBugs() {
        var cart = Cart(bugs: [])
        #expect(cart.total == 450)
        press(5) { cart.decrease(.notebook) }
        #expect(cart.quantity(of: .notebook) == 0)
        #expect(cart.total == 150)
    }
}

@Suite("買い物かご：わざと入れたバグ以外は、正しく動く")
struct CorrectCartTests {
    @Test("最初は、ノート300円とペン150円が1個ずつ")
    func initialValues() {
        #expect(Product.allCases.map(\.name) == ["ノート", "ペン"])
        #expect(Product.allCases.map(\.price) == [300, 150])
        #expect(Product.allCases.map { Cart().quantity(of: $0) } == [1, 1])
    }

    @Test("個数は10個で止まる", arguments: Product.allCases)
    func upperLimit(product: Product) {
        var cart = Cart()
        press(8) { cart.increase(product) }
        #expect(cart.quantity(of: product) == 9)
        #expect(cart.canIncrease(product))
        press(5) { cart.increase(product) }
        #expect(cart.quantity(of: product) == 10)
        #expect(!cart.canIncrease(product))
    }

    @Test("金額は3けたごとに区切る", arguments: [(0, "0円"), (500, "500円"), (4550, "4,550円"), (-100, "-100円")])
    func yen(amount: Int, text: String) {
        #expect(Cart.yen(amount) == text)
    }
}

private extension Cart {
    mutating func set(_ product: Product, to target: Int) {
        while quantity(of: product) < target { increase(product) }
        while quantity(of: product) > target { decrease(product) }
    }
}

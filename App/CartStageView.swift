import GameCore
import SwiftUI

/// ステージ2 買い物かご
struct CartStageView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        StageFrame(stage: .cart, number: 2, onNext: game.finishCart) {
            VStack(alignment: .leading, spacing: 20) {
                Text("買い物かご").font(.title.bold())

                ForEach(Product.allCases, id: \.self) { product in
                    row(product)
                    Divider()
                }

                Text("送料無料")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .huntSpot(.shipping, id: "shipping", label: "送料無料")

                HStack {
                    Text("合計")
                    Spacer()
                    Text(game.cart.totalText)
                        .monospacedDigit()
                        .accessibilityIdentifier("cart.total")
                }
                .font(.title2.bold())
                .frame(minHeight: 44)
                .huntSpot(.total, id: "total", label: "合計金額")

                Text("個数は、1つの商品につき\(Cart.maxQuantity)個までです。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func row(_ product: Product) -> some View {
        // 「−」と個数はどちらもP4の正解なので、間にすき間を作らない。
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name).font(.headline)
                Text(Cart.yen(product.price)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .accessibilityElement(children: .combine)
            .huntSpot(.productInfo(product), id: "\(product.rawValue).info", label: product.name)

            stepButton("minus", label: "\(product.name)を1個へらす") { game.cart.decrease(product) }
                .accessibilityIdentifier("cart.\(product.rawValue).minus")
                .huntSpot(.minusButton(product), id: "\(product.rawValue).minus", label: "\(product.name)の「−」ボタン")

            Text(String(game.cart.quantity(of: product)))
                .font(.title3.bold())
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: 68, height: 44)
                .accessibilityIdentifier("cart.\(product.rawValue).quantity")
                .huntSpot(.quantity(product), id: "\(product.rawValue).quantity", label: "\(product.name)の個数")

            stepButton("plus", label: "\(product.name)を1個ふやす") { game.cart.increase(product) }
                .disabled(!game.cart.canIncrease(product))
                .accessibilityIdentifier("cart.\(product.rawValue).plus")
                .huntSpot(.plusButton(product), id: "\(product.rawValue).plus", label: "\(product.name)の「＋」ボタン")
        }
    }

    /// 押し続けると、続けて増減する。
    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 44, height: 44)
                .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 10))
        }
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(label)
    }
}

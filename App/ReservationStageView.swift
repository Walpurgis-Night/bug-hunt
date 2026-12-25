import GameCore
import SwiftUI

/// ステージ3 予約
struct ReservationStageView: View {
    @Environment(GameModel.self) private var game

    var body: some View {
        StageFrame(stage: .reservation, number: 3, onNext: game.finishReservation) {
            VStack(alignment: .leading, spacing: 20) {
                Text("予約").font(.title.bold())

                row("日付") { datePicker }
                    .huntSpot(.dateField, id: "date", label: "日付の欄")
                Divider()
                row("時間") { timePicker }
                    .huntSpot(.timeField, id: "time", label: "時間の欄")
                Divider()

                Button {
                    game.reservation.reserve(now: .now)
                } label: {
                    Text("予約する").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("reservation.reserve")
                .huntSpot(.reserveButton, id: "reserve", label: "予約するボタン")

                Button {
                    game.reservation.cancel()
                } label: {
                    Text("キャンセル").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .accessibilityIdentifier("reservation.cancel")
                .huntSpot(.cancelButton, id: "cancel", label: "キャンセルボタン")

                if let message = game.reservation.message {
                    ResultMessage(text: message.text, succeeded: message == .reserved || message == .cancelled)
                        .accessibilityIdentifier("reservation.message")
                        .huntSpot(
                            .reservationMessage(bug: game.reservation.messageBug),
                            id: "message",
                            label: message.text
                        )
                }
            }
        }
    }

    private func row(_ title: String, @ViewBuilder input: () -> some View) -> some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            input()
        }
        .frame(minHeight: 44)
    }

    private var datePicker: some View {
        let date = Binding {
            game.reservation.date
        } set: {
            game.reservation.select(date: $0, now: .now)
        }
        return Group {
            if game.reservation.allowsPastDates {
                DatePicker("日付", selection: date, displayedComponents: .date)
            } else {
                DatePicker("日付", selection: date, in: Calendar.current.startOfDay(for: .now)..., displayedComponents: .date)
            }
        }
        .datePickerStyle(.compact)
        .labelsHidden()
        .environment(\.locale, Locale(identifier: "ja_JP"))
        .environment(\.calendar, Calendar(identifier: .gregorian))
        .accessibilityIdentifier("reservation.date")
    }

    @ViewBuilder private var timePicker: some View {
        if let hour = game.reservation.hour {
            Picker("時間", selection: Binding {
                hour
            } set: {
                game.reservation.select(hour: $0)
            }) {
                ForEach(game.reservation.availableHours(now: .now), id: \.self) { hour in
                    Text(verbatim: "\(hour):00").tag(hour)
                }
            }
            .pickerStyle(.menu)
            .accessibilityIdentifier("reservation.time")
        } else {
            Text(ReservationMessage.closedToday.text)
                .foregroundStyle(.secondary)
        }
    }
}

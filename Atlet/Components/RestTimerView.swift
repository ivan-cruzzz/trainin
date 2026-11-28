import SwiftUI

/// Таймер отдыха (спека §6.2): отсчёт, «+30 с», «Пропустить», автозакрытие на нуле.
struct RestTimerView: View {

    let initialSeconds: Int
    let onDone: () -> Void

    @State private var endDate = Date()
    @State private var now = Date()
    @State private var started = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let remaining = max(Int(endDate.timeIntervalSince(now)), 0)
        HStack(spacing: 16) {
            Image(systemName: "timer")
                .font(.title2)
                .foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 0) {
                Text("Отдых").font(.caption).foregroundStyle(.secondary)
                Text(timeString(remaining))
                    .font(.title2.monospacedDigit().weight(.semibold))
            }
            Spacer()
            Button("+30 с") {
                endDate = endDate.addingTimeInterval(30)
            }
            .buttonStyle(.bordered)
            Button("Пропустить", action: onDone)
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onAppear {
            if !started {
                endDate = Date().addingTimeInterval(TimeInterval(initialSeconds))
                started = true
            }
        }
        .onReceive(timer) { moment in
            now = moment
            if started && endDate <= moment {
                onDone()
            }
        }
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

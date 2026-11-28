import SwiftUI

/// Таймер отдыха с кнопками «+30 с» и «Пропустить» (спека §6.2).
struct RestTimerView: View {

    let initialSeconds: Int
    let onDone: () -> Void

    @State private var endDate = Date().addingTimeInterval(TimeInterval(150))
    @State private var started = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(Int(endDate.timeIntervalSince(context.date)), 0)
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
                Button("+30 с") { endDate.addTimeInterval(30) }
                    .buttonStyle(.bordered)
                Button("Пропустить", action: onDone)
                    .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .onAppear {
            if !started {
                endDate = Date().addingTimeInterval(TimeInterval(initialSeconds))
                started = true
            }
        }
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

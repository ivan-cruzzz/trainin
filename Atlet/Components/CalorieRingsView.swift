import SwiftUI

/// Три концентрических кольца: калории, белок, жиры+углеводы (спека §8).
struct CalorieRingsView: View {

    let eatenKcal: Double
    let targetKcal: Double
    let protein: Double
    let proteinTarget: Double
    let carbFatKcal: Double
    let carbFatTarget: Double

    var body: some View {
        let kcalRatio = targetKcal > 0 ? min(eatenKcal / targetKcal, 1) : 0
        let proteinRatio = proteinTarget > 0 ? min(protein / proteinTarget, 1) : 0
        let carbFatRatio = carbFatTarget > 0 ? min(carbFatKcal / carbFatTarget, 1) : 0

        ZStack {
            ring(color: .blue, ratio: carbFatRatio, size: 88)
            ring(color: .green, ratio: proteinRatio, size: 68)
            ring(color: .accentColor, ratio: kcalRatio, size: 48)
            VStack(spacing: 0) {
                Text("\(Int(eatenKcal.rounded()))")
                    .font(.headline)
                Text("из \(Int(targetKcal.rounded()))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 96, height: 96)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func ring(color: Color, ratio: Double, size: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 9)
            Circle()
                .trim(from: 0, to: ratio)
                .stroke(color, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
    }

    private var accessibilityText: String {
        let left = max(targetKcal - eatenKcal, 0)
        let proteinLeft = max(proteinTarget - protein, 0)
        return "Съедено \(Int(eatenKcal)) из \(Int(targetKcal)) килокалорий, осталось \(Int(left)). Белка осталось \(Int(proteinLeft)) граммов."
    }
}

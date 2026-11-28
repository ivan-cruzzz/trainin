import SwiftData
import SwiftUI

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            ContentUnavailableView("Сегодня", systemImage: "house.fill")
                .tabItem { Label("Сегодня", systemImage: "house.fill") }

            ContentUnavailableView("Тренировки", systemImage: "dumbbell.fill")
                .tabItem { Label("Тренировки", systemImage: "dumbbell.fill") }

            ContentUnavailableView("Питание", systemImage: "fork.knife")
                .tabItem { Label("Питание", systemImage: "fork.knife") }

            ContentUnavailableView("Прогресс", systemImage: "chart.line.uptrend.xyaxis")
                .tabItem { Label("Прогресс", systemImage: "chart.line.uptrend.xyaxis") }
        }
        .onAppear {
            ContentSeeder.seedIfNeeded(context: modelContext)
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(for: AppModelContainer.models)
}

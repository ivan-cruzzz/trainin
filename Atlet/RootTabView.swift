import SwiftUI

struct RootTabView: View {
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
    }
}

#Preview {
    RootTabView()
}

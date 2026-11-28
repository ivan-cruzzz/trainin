import SwiftData
import SwiftUI

@main
struct AtletApp: App {
    var body: some Scene {
        WindowGroup {
            RootGate()
                .modelContainer(for: AppModelContainer.models)
        }
    }
}

/// Если профиля нет — онбординг поверх, иначе вкладки (спека §6.3).
struct RootGate: View {
    @Query private var profiles: [UserProfile]

    var body: some View {
        if profiles.isEmpty {
            ProfileOnboardingView()
        } else {
            RootTabView()
        }
    }
}

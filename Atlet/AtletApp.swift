import SwiftData
import SwiftUI

@main
struct AtletApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(for: AppModelContainer.models)
        }
    }
}

import SwiftData
import SwiftUI

@main
struct GolfCoachApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try PersistenceController.makeContainer()
        } catch {
            fatalError("Failed to create local SwiftData container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .onAppear {
                    DemoDataSeeder.seedIfNeeded(container: container)
                }
        }
        .modelContainer(container)
    }
}

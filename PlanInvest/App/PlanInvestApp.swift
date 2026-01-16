import SwiftUI
import SwiftData

@main
struct PlanInvestApp: App {
    let modelContainer: ModelContainer

    @StateObject private var updateManager = UpdateManager()

    init() {
        do {
            modelContainer = try ModelContainer(
                for: Asset.self, MacroScenario.self, NewsItem.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
        } catch {
            fatalError("Falha ao inicializar ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(updateManager)
        }
        .modelContainer(modelContainer)
    }
}

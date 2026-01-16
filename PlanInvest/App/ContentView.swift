import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Carteira", systemImage: "chart.pie.fill")
                }
                .tag(0)

            MacroAnalysisView()
                .tabItem {
                    Label("Macro", systemImage: "globe.americas.fill")
                }
                .tag(1)

            NewsListView()
                .tabItem {
                    Label("Notícias", systemImage: "newspaper.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Asset.self, MacroScenario.self, NewsItem.self], inMemory: true)
        .environmentObject(UpdateManager())
}

import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            RoundListView()
                .tabItem { Label("Rounds", systemImage: "flag.fill") }
                .accessibilityIdentifier("tab.rounds")

            StatsDashboardView()
                .tabItem { Label("Stats", systemImage: "chart.xyaxis.line") }
                .accessibilityIdentifier("tab.stats")

            PracticeListView()
                .tabItem { Label("Practice", systemImage: "figure.golf") }
                .accessibilityIdentifier("tab.practice")

            DrillLibraryView()
                .tabItem { Label("Drills", systemImage: "list.bullet.clipboard") }
                .accessibilityIdentifier("tab.drills")

            MoreView()
                .tabItem { Label("More", systemImage: "ellipsis.circle") }
                .accessibilityIdentifier("tab.more")
        }
        .tint(GolfTheme.fairway)
    }
}

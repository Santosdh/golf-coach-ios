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

            HandicapView()
                .tabItem { Label("Handicap", systemImage: "number") }
                .accessibilityIdentifier("tab.handicap")

            CourseListView()
                .tabItem { Label("Courses", systemImage: "map") }
                .accessibilityIdentifier("tab.courses")
        }
        .tint(GolfTheme.fairway)
    }
}

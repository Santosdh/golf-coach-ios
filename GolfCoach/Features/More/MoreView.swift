import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Handicap") { HandicapView() }
                NavigationLink("Courses") { CourseListView() }
                NavigationLink("Settings") { SettingsView() }
            }
            .navigationTitle("More")
        }
    }
}

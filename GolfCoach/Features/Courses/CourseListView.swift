import GolfCore
import SwiftData
import SwiftUI

struct CourseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CourseEntity.name) private var courses: [CourseEntity]
    @State private var editorCourse: Course?
    @State private var isCreating = false

    var body: some View {
        NavigationStack {
            Group {
                if courses.isEmpty {
                    EmptyStateView(
                        title: "No courses yet",
                        message: "Add a course with tees, rating, slope, and hole pars before you start a round.",
                        systemImage: "map"
                    )
                } else {
                    List {
                        ForEach(courses, id: \.id) { entity in
                            let course = GolfMapping.course(from: entity)
                            Button {
                                editorCourse = course
                            } label: {
                                CourseRow(course: course)
                            }
                            .foregroundStyle(.primary)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Courses")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isCreating = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("courses.add")
                }
            }
            .sheet(isPresented: $isCreating) {
                CourseEditorView(course: nil)
            }
            .sheet(item: $editorCourse) { course in
                CourseEditorView(course: course)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(courses[index])
        }
        try? modelContext.save()
    }
}

private struct CourseRow: View {
    let course: Course

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(course.name)
                .font(.headline)
            Text("\(course.holeCount) holes · Par \(course.par) · \(course.tees.count) tee\(course.tees.count == 1 ? "" : "s")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

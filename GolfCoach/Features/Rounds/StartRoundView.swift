import GolfCore
import SwiftData
import SwiftUI

struct StartRoundView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CourseEntity.name) private var courseEntities: [CourseEntity]

    var onStarted: (UUID) -> Void

    @State private var selectedCourseID: UUID?
    @State private var selectedTeeID: UUID?
    @State private var date = Date()
    @State private var conditions = ""
    @State private var notes = ""

    private var courses: [Course] {
        courseEntities.map(GolfMapping.course(from:))
    }

    private var selectedCourse: Course? {
        courses.first { $0.id == selectedCourseID } ?? courses.first
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    Picker("Course", selection: $selectedCourseID) {
                        ForEach(courses) { course in
                            Text(course.name).tag(Optional(course.id))
                        }
                    }
                    if let course = selectedCourse {
                        Picker("Tees", selection: $selectedTeeID) {
                            ForEach(course.tees) { tee in
                                Text("\(tee.name) · \(Formatters.oneDecimal(tee.courseRating)) / \(tee.slope)")
                                    .tag(Optional(tee.id))
                            }
                        }
                    }
                }

                Section("Round") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Conditions (wind, rain…)", text: $conditions)
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("Start Round")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") { start() }
                        .disabled(selectedCourse == nil)
                        .accessibilityIdentifier("round.start")
                }
            }
            .onAppear {
                if selectedCourseID == nil {
                    selectedCourseID = courses.first?.id
                }
                if selectedTeeID == nil {
                    selectedTeeID = selectedCourse?.tees.first?.id
                }
            }
            .onChange(of: selectedCourseID) { _, _ in
                selectedTeeID = selectedCourse?.tees.first?.id
            }
        }
    }

    private func start() {
        guard let course = selectedCourse else { return }
        let tee = course.tees.first { $0.id == selectedTeeID } ?? course.tees[0]
        let round = Round.start(course: course, tee: tee, date: date, conditions: conditions, notes: notes)
        modelContext.insert(GolfMapping.makeRoundEntity(from: round))
        try? modelContext.save()
        dismiss()
        onStarted(round.id)
    }
}

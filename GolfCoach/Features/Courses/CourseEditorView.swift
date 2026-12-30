import GolfCore
import SwiftData
import SwiftUI

struct CourseEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var storedCourses: [CourseEntity]

    private let existingID: UUID?

    @State private var name: String
    @State private var holeCount: Int
    @State private var holes: [HoleDefinition]
    @State private var tees: [TeeSet]
    @State private var errorMessage: String?

    init(course: Course?) {
        existingID = course?.id
        let initialHoles = course?.holes ?? Self.defaultHoles(count: 18)
        _name = State(initialValue: course?.name ?? "")
        _holeCount = State(initialValue: course?.holeCount ?? 18)
        _holes = State(initialValue: initialHoles)
        _tees = State(initialValue: course?.tees ?? [TeeSet(name: "White", courseRating: 72.0, slope: 113)])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    TextField("Name", text: $name)
                        .accessibilityIdentifier("course.name")
                    Picker("Holes", selection: $holeCount) {
                        Text("9").tag(9)
                        Text("18").tag(18)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: holeCount) { _, newValue in
                        holes = Self.resized(holes, to: newValue)
                    }
                }

                Section("Tees") {
                    ForEach($tees) { $tee in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Tee name", text: $tee.name)
                            HStack {
                                Text("Rating")
                                Spacer()
                                TextField("Rating", value: $tee.courseRating, format: .number.precision(.fractionLength(1)))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 80)
                            }
                            Stepper("Slope \(tee.slope)", value: $tee.slope, in: 55...155)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { tees.remove(atOffsets: $0) }

                    Button("Add tee set") {
                        tees.append(TeeSet(name: "Tee \(tees.count + 1)", courseRating: 72.0, slope: 113))
                    }
                }

                Section("Holes") {
                    ForEach($holes) { $hole in
                        HStack {
                            Text("Hole \(hole.number)")
                                .frame(width: 72, alignment: .leading)
                            Stepper("Par \(hole.par)", value: $hole.par, in: 3...6)
                            Spacer()
                            Text("SI")
                                .foregroundStyle(.secondary)
                            TextField(
                                "SI",
                                value: Binding(
                                    get: { hole.strokeIndex ?? hole.number },
                                    set: { hole.strokeIndex = $0 }
                                ),
                                format: .number
                            )
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 40)
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(existingID == nil ? "New Course" : "Edit Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .accessibilityIdentifier("course.save")
                }
            }
        }
    }

    private func save() {
        let course = Course(
            id: existingID ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            tees: tees,
            holes: holes
        )
        let errors = CourseValidator.validate(course)
        if let first = errors.first {
            errorMessage = message(for: first)
            return
        }

        if let existingID, let entity = storedCourses.first(where: { $0.id == existingID }) {
            GolfMapping.apply(course, to: entity, in: modelContext)
        } else {
            modelContext.insert(GolfMapping.makeCourseEntity(from: course))
        }
        try? modelContext.save()
        dismiss()
    }

    private func message(for error: CourseValidationError) -> String {
        switch error {
        case .emptyName: return "Enter a course name."
        case .noTees: return "Add at least one tee set."
        case .invalidHoleCount: return "Courses must have 9 or 18 holes."
        case .invalidPar(let hole, _): return "Hole \(hole) needs a par between 3 and 6."
        case .duplicateHoleNumbers: return "Hole numbers must be unique."
        case .invalidSlope(let tee, _): return "\(tee) slope must be between 55 and 155."
        case .invalidRating(let tee, _): return "\(tee) needs a course rating greater than 0."
        case .duplicateTeeNames: return "Tee names must be unique."
        case .invalidStrokeIndex(let hole, _): return "Hole \(hole) has an invalid stroke index."
        }
    }

    private static func defaultHoles(count: Int) -> [HoleDefinition] {
        let pars18 = [4, 4, 3, 5, 4, 4, 3, 4, 5, 4, 3, 4, 5, 4, 4, 3, 5, 4]
        return (1...count).map { number in
            HoleDefinition(number: number, par: pars18[number - 1], strokeIndex: number)
        }
    }

    private static func resized(_ holes: [HoleDefinition], to count: Int) -> [HoleDefinition] {
        if holes.count == count { return holes }
        if holes.count > count { return Array(holes.prefix(count)) }
        var next = holes
        let defaults = defaultHoles(count: count)
        for number in (holes.count + 1)...count {
            next.append(defaults[number - 1])
        }
        return next
    }
}

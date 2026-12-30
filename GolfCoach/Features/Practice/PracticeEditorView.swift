import GolfCore
import SwiftData
import SwiftUI

struct PracticeEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var storedSessions: [PracticeSessionEntity]
    @Query private var storedResults: [DrillResultEntity]

    private let existingID: UUID?

    @State private var date: Date
    @State private var durationMinutes: Int
    @State private var location: PracticeLocation
    @State private var focus: PracticeFocus
    @State private var drillID: String
    @State private var repsMade: Int
    @State private var repsAttempted: Int
    @State private var notes: String

    init(session: PracticeSession?) {
        existingID = session?.id
        _date = State(initialValue: session?.date ?? Date())
        _durationMinutes = State(initialValue: session?.durationMinutes ?? 30)
        _location = State(initialValue: session?.location ?? .range)
        _focus = State(initialValue: session?.focus ?? .irons)
        _drillID = State(initialValue: session?.drillID ?? "")
        _repsMade = State(initialValue: session?.repsMade ?? 0)
        _repsAttempted = State(initialValue: session?.repsAttempted ?? 10)
        _notes = State(initialValue: session?.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Stepper("Duration \(durationMinutes) min", value: $durationMinutes, in: 5...240, step: 5)
                Picker("Location", selection: $location) {
                    ForEach(PracticeLocation.allCases, id: \.self) { item in
                        Text(item.displayName).tag(item)
                    }
                }
                Picker("Focus", selection: $focus) {
                    ForEach(PracticeFocus.allCases, id: \.self) { item in
                        Text(item.displayName).tag(item)
                    }
                }
                Picker("Drill", selection: $drillID) {
                    Text("None").tag("")
                    ForEach(CoachingCatalog.drills.drills) { drill in
                        Text(drill.name).tag(drill.id)
                    }
                }
                Stepper("Made \(repsMade)", value: $repsMade, in: 0...50)
                Stepper("Attempted \(repsAttempted)", value: $repsAttempted, in: 0...50)
                TextField("Notes", text: $notes, axis: .vertical)
            }
            .navigationTitle(existingID == nil ? "New session" : "Edit session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .accessibilityIdentifier("practice.save")
                }
            }
        }
    }

    private func save() {
        let session = PracticeSession(
            id: existingID ?? UUID(),
            date: date,
            durationMinutes: durationMinutes,
            location: location,
            focus: focus,
            drillID: drillID.isEmpty ? nil : drillID,
            repsMade: repsAttempted > 0 ? repsMade : nil,
            repsAttempted: repsAttempted > 0 ? repsAttempted : nil,
            notes: notes
        )

        if let existingID, let entity = storedSessions.first(where: { $0.id == existingID }) {
            PracticeMapping.apply(session, to: entity)
        } else {
            modelContext.insert(PracticeMapping.entity(from: session))
        }

        storedResults.filter { $0.sessionID == session.id }.forEach { modelContext.delete($0) }
        if let drillID = session.drillID,
           let drill = CoachingCatalog.drills.drill(id: drillID),
           let makes = session.repsMade,
           let attempts = session.repsAttempted {
            let result = RecommendationEngine.makeResult(
                drill: drill,
                sessionID: session.id,
                date: session.date,
                makes: makes,
                attempts: attempts
            )
            modelContext.insert(
                DrillResultEntity(
                    id: result.id,
                    drillID: result.drillID,
                    sessionID: result.sessionID,
                    date: result.date,
                    makes: result.makes,
                    attempts: result.attempts,
                    hitSuccessMetric: result.hitSuccessMetric
                )
            )
        }

        try? modelContext.save()
        dismiss()
    }
}

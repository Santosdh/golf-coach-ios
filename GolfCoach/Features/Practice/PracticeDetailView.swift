import GolfCore
import SwiftData
import SwiftUI

struct PracticeDetailView: View {
    let sessionID: UUID
    @Query private var sessions: [PracticeSessionEntity]
    @State private var isEditing = false

    init(sessionID: UUID) {
        self.sessionID = sessionID
        _sessions = Query(filter: #Predicate<PracticeSessionEntity> { $0.id == sessionID })
    }

    private var session: PracticeSession? {
        sessions.first.map(PracticeMapping.session(from:))
    }

    var body: some View {
        Group {
            if let session {
                List {
                    LabeledContent("Date", value: Formatters.roundDate.string(from: session.date))
                    if let duration = session.durationMinutes {
                        LabeledContent("Duration", value: "\(duration) min")
                    }
                    LabeledContent("Location", value: session.location.displayName)
                    LabeledContent("Focus", value: session.focus.displayName)
                    if let drillID = session.drillID, let drill = CoachingCatalog.drills.drill(id: drillID) {
                        NavigationLink(drill.name) { DrillDetailView(drill: drill) }
                    }
                    if let result = session.resultLabel {
                        LabeledContent("Result", value: result)
                    }
                    if !session.notes.isEmpty {
                        Text(session.notes)
                    }
                }
                .navigationTitle("Practice session")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { isEditing = true }
                    }
                }
                .sheet(isPresented: $isEditing) {
                    PracticeEditorView(session: session)
                }
            } else {
                ProgressView()
            }
        }
    }
}

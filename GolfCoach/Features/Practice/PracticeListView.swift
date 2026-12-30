import Charts
import GolfCore
import SwiftData
import SwiftUI

struct PracticeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PracticeSessionEntity.date, order: .reverse) private var sessions: [PracticeSessionEntity]
    @State private var isAdding = false
    @State private var editing: PracticeSession?

    private var mapped: [PracticeSession] {
        sessions.map(PracticeMapping.session(from:))
    }

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    EmptyStateView(
                        title: "No practice yet",
                        message: "Log range, home, or course sessions and track drill results over time.",
                        systemImage: "figure.golf"
                    )
                } else {
                    List {
                        Section {
                            chart
                        }
                        Section("Sessions") {
                            ForEach(sessions, id: \.id) { entity in
                                let session = PracticeMapping.session(from: entity)
                                NavigationLink {
                                    PracticeDetailView(sessionID: session.id)
                                } label: {
                                    PracticeRow(session: session)
                                }
                            }
                            .onDelete(perform: delete)
                        }
                    }
                }
            }
            .navigationTitle("Practice")
            .safeAreaPadding(.bottom, 24)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAdding = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("practice.add")
                }
            }
            .sheet(isPresented: $isAdding) {
                PracticeEditorView(session: nil)
            }
            .sheet(item: $editing) { session in
                PracticeEditorView(session: session)
            }
        }
    }

    private var chart: some View {
        let points = PracticeStats.timeByFocus(sessions: mapped)
        return VStack(alignment: .leading, spacing: 8) {
            Text("Practice time by focus")
                .font(.headline)
            Chart(points) { point in
                BarMark(
                    x: .value("Focus", point.focus.displayName),
                    y: .value("Minutes", point.minutes)
                )
                .foregroundStyle(GolfTheme.fairway)
            }
            .frame(height: 180)
        }
        .padding(.vertical, 4)
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let session = sessions[index]
            let sessionID = session.id
            let results = (try? modelContext.fetch(FetchDescriptor<DrillResultEntity>())) ?? []
            results.filter { $0.sessionID == sessionID }.forEach { modelContext.delete($0) }
            modelContext.delete(session)
        }
        try? modelContext.save()
    }
}

private struct PracticeRow: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.focus.displayName)
                    .font(.headline)
                Spacer()
                if let duration = session.durationMinutes {
                    Text("\(duration) min")
                        .foregroundStyle(.secondary)
                }
            }
            Text("\(Formatters.roundDate.string(from: session.date)) · \(session.location.displayName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let result = session.resultLabel {
                Text(result)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

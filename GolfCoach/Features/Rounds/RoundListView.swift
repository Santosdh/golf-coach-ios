import GolfCore
import SwiftData
import SwiftUI

struct RoundListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RoundEntity.date, order: .reverse) private var rounds: [RoundEntity]
    @Query(sort: \CourseEntity.name) private var courses: [CourseEntity]
    @State private var isStartingRound = false
    @State private var activeRoundID: UUID?

    var body: some View {
        NavigationStack {
            Group {
                if rounds.isEmpty {
                    EmptyStateView(
                        title: "No rounds yet",
                        message: courses.isEmpty
                            ? "Add a course, then start a round and enter scores hole by hole."
                            : "Start a round and enter scores hole by hole.",
                        systemImage: "flag"
                    )
                } else {
                    List {
                        ForEach(rounds, id: \.id) { entity in
                            let round = GolfMapping.round(from: entity)
                            NavigationLink {
                                if round.status == .inProgress {
                                    RoundEntryView(roundID: round.id)
                                } else {
                                    RoundDetailView(roundID: round.id)
                                }
                            } label: {
                                RoundRow(round: round)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Rounds")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isStartingRound = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(courses.isEmpty)
                    .accessibilityIdentifier("rounds.add")
                }
            }
            .sheet(isPresented: $isStartingRound) {
                StartRoundView { roundID in
                    activeRoundID = roundID
                }
            }
            .navigationDestination(item: $activeRoundID) { roundID in
                RoundEntryView(roundID: roundID)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rounds[index])
        }
        try? modelContext.save()
    }
}

private struct RoundRow: View {
    let round: Round

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(round.courseName)
                    .font(.headline)
                Spacer()
                if round.status == .inProgress {
                    Text("In progress")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(GolfTheme.sand.opacity(0.25), in: Capsule())
                } else {
                    Text(Formatters.score(round.grossScore))
                        .font(.title3.weight(.semibold).monospacedDigit())
                    Text(Formatters.vsPar(round.scoreVsPar))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Text("\(Formatters.roundDate.string(from: round.date)) · \(round.teeName) tees")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

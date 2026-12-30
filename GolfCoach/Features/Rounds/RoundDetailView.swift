import Charts
import GolfCore
import SwiftData
import SwiftUI

struct RoundDetailView: View {
    let roundID: UUID

    @Query private var storedRounds: [RoundEntity]
    @State private var isEditing = false

    init(roundID: UUID) {
        self.roundID = roundID
        _storedRounds = Query(filter: #Predicate<RoundEntity> { $0.id == roundID })
    }

    private var round: Round? {
        storedRounds.first.map(GolfMapping.round(from:))
    }

    var body: some View {
        Group {
            if let round {
                List {
                    Section {
                        LabeledContent("Date", value: Formatters.roundDate.string(from: round.date))
                        LabeledContent("Tees", value: round.teeName)
                        LabeledContent("Rating / Slope", value: "\(Formatters.oneDecimal(round.courseRating)) / \(round.slope)")
                        LabeledContent("Score", value: "\(round.grossScore) (\(Formatters.vsPar(round.scoreVsPar)))")
                        if !round.conditions.isEmpty {
                            LabeledContent("Conditions", value: round.conditions)
                        }
                        if !round.notes.isEmpty {
                            Text(round.notes)
                        }
                    }

                    Section("Round stats") {
                        let stats = StatsEngine.stats(for: round)
                        LabeledContent("Putts", value: "\(stats.putts)")
                        LabeledContent("Fairways", value: Formatters.percent(stats.fairwayPercentage))
                        LabeledContent("GIR", value: Formatters.percent(stats.girPercentage))
                        LabeledContent("Up & down", value: Formatters.percent(stats.upAndDownPercentage))
                        LabeledContent("Sand saves", value: Formatters.percent(stats.sandSavePercentage))
                        LabeledContent("Penalties", value: "\(stats.penaltyStrokes)")
                    }

                    Section("Scorecard") {
                        ForEach(round.holes) { hole in
                            HStack {
                                Text("\(hole.holeNumber)")
                                    .frame(width: 28, alignment: .leading)
                                    .foregroundStyle(.secondary)
                                Text("Par \(hole.par)")
                                    .frame(width: 52, alignment: .leading)
                                Spacer()
                                Text("\(hole.score)")
                                    .font(.headline.monospacedDigit())
                                Text(Formatters.vsPar(hole.scoreVsPar))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 32, alignment: .trailing)
                                Text("\(hole.putts)p")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 32, alignment: .trailing)
                            }
                        }
                    }
                }
                .toolbar(.hidden, for: .tabBar)
                .navigationTitle(round.courseName)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { isEditing = true }
                    }
                }
                .sheet(isPresented: $isEditing) {
                    NavigationStack {
                        RoundEntryView(roundID: roundID)
                    }
                }
            } else {
                ProgressView()
            }
        }
    }
}

import Charts
import GolfCore
import SwiftData
import SwiftUI

struct HandicapView: View {
    @Query(sort: \RoundEntity.date, order: .reverse) private var storedRounds: [RoundEntity]

    private var snapshot: HandicapSnapshot {
        HandicapEngine.snapshot(rounds: storedRounds.map(GolfMapping.round(from:)))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Unofficial handicap")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(Formatters.index(snapshot.current.index))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .accessibilityIdentifier("handicap.index")
                        Text(statusText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                if !snapshot.history.isEmpty {
                    Section("Index trend") {
                        Chart(snapshot.history) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Index", point.index)
                            )
                            .foregroundStyle(GolfTheme.fairway)
                            PointMark(
                                x: .value("Date", point.date),
                                y: .value("Index", point.index)
                            )
                            .foregroundStyle(GolfTheme.fairway)
                            .symbolSize(60)
                        }
                        .frame(height: 200)
                    }
                }

                Section("Scoring record") {
                    if snapshot.differentials.isEmpty {
                        Text("Complete three 18-hole rounds to establish an unofficial index.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(snapshot.differentials.reversed()) { differential in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(differential.courseName)
                                        .font(.headline)
                                    Spacer()
                                    Text(String(format: "%.1f", differential.differential))
                                        .font(.headline.monospacedDigit())
                                }
                                Text("\(Formatters.roundDate.string(from: differential.date)) · \(differential.teeName) · Gross \(differential.grossScore) · Adj \(differential.adjustedGrossScore)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Section("How this unofficial index is calculated") {
                    Text("Score Differential = (113 / Slope) × (Adjusted Gross Score − Course Rating).")
                    Text("The index averages the best differentials from the last 20 scores using the WHS table, including the −2.0 / −1.0 adjustments when fewer than 20 scores are posted. An index appears after 3 completed 18-hole rounds.")
                    Text("Before an index exists, hole scores are capped at par + 5. After that, net double bogey is applied from the Course Handicap and stroke indexes.")
                    Text("This is not an official WHS Handicap Index. Playing Conditions Calculation, soft/hard caps, exceptional-score reductions, and 9-hole expected-score conversion are not applied. 9-hole rounds still count toward stats.")
                }
            }
            .navigationTitle("Handicap")
            .safeAreaPadding(.bottom, 88)
        }
    }

    private var statusText: String {
        if snapshot.current.needsMoreRounds {
            let remaining = max(0, HandicapEngine.minimumScoresForIndex - snapshot.current.differentialsAvailable)
            return "Need \(remaining) more completed 18-hole round\(remaining == 1 ? "" : "s")."
        }
        let used = snapshot.current.differentialsUsed
        let available = snapshot.current.differentialsAvailable
        let adjustment = snapshot.current.adjustment
        if adjustment == 0 {
            return "Best \(used) of last \(available) differentials."
        }
        return String(format: "Best %d of last %d differentials, adjustment %.1f.", used, available, adjustment)
    }
}

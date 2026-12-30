import GolfCore
import SwiftData
import SwiftUI

struct GapAnalysisView: View {
    @Query(sort: \RoundEntity.date, order: .reverse) private var storedRounds: [RoundEntity]
    @Query private var settingsRows: [GolferSettingsEntity]
    @Query private var storedResults: [DrillResultEntity]
    @Environment(\.modelContext) private var modelContext

    private var settings: GolferSettingsEntity {
        settingsRows.first ?? SettingsStore.current(in: modelContext)
    }

    private var report: GapReport? {
        GapEngine.report(
            rounds: storedRounds.map(GolfMapping.round(from:)),
            table: CoachingCatalog.table(using: settings),
            targetBand: settings.targetBand,
            window: settings.statsWindow
        )
    }

    private var recommendations: [GapRecommendation] {
        guard let report else { return [] }
        return RecommendationEngine.recommendations(
            for: report.topGaps,
            library: CoachingCatalog.drills,
            results: storedResults.map(PracticeMapping.result(from:))
        )
    }

    var body: some View {
        Group {
            if let report {
                List {
                    Section {
                        Text("Comparing your last \(report.windowRoundCount) completed rounds with typical \(bandLabel(report.targetBand)) numbers.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Typical values are coaching estimates of amateur averages, not one dataset. Gaps are ranked by distance from the next better band, normalized by the spread between bands.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if report.topGaps.isEmpty {
                        Section {
                            Text("You are matching or beating the typical numbers for this band in the current window.")
                        }
                    } else {
                        Section("Top gaps") {
                            ForEach(recommendations) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(item.gap.stat.displayName)
                                        .font(.headline)
                                    Text(item.gap.explanation)
                                    Text("You \(format(item.gap.playerValue, stat: item.gap.stat)) · typical \(format(item.gap.targetTypical, stat: item.gap.stat))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    ForEach(item.drills) { recommendation in
                                        NavigationLink {
                                            DrillDetailView(drill: recommendation.drill)
                                        } label: {
                                            Label(recommendation.drill.name, systemImage: "figure.golf")
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    Section("All gaps") {
                        ForEach(report.rankedGaps) { gap in
                            HStack {
                                Text(gap.stat.displayName)
                                Spacer()
                                Text(String(format: "%.2f", gap.normalizedGap))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            } else {
                EmptyStateView(
                    title: "No gap report yet",
                    message: "Finish a round to compare your recent stats with typical numbers for your target band.",
                    systemImage: "chart.bar.doc.horizontal"
                )
            }
        }
            .navigationTitle("Where am I losing strokes")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaPadding(.bottom, 88)
        .accessibilityIdentifier("gap.view")
    }

    private func bandLabel(_ band: Int) -> String {
        band == 0 ? "scratch" : "\(band)-handicap"
    }

    private func format(_ value: Double, stat: StatKey) -> String {
        stat.isPercentage ? String(format: "%.0f%%", value) : String(format: "%.1f", value)
    }
}

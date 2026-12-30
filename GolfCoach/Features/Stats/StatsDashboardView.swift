import Charts
import GolfCore
import SwiftData
import SwiftUI

struct StatsDashboardView: View {
    @Query(sort: \RoundEntity.date, order: .reverse) private var storedRounds: [RoundEntity]
    @State private var window: StatsWindow = .all

    private var rounds: [Round] {
        storedRounds.map(GolfMapping.round(from:)).filter(\.isComplete)
    }

    private var filteredRounds: [Round] {
        let sorted = rounds.sorted { $0.date > $1.date }
        switch window {
        case .last5: return Array(sorted.prefix(5))
        case .last10: return Array(sorted.prefix(10))
        case .last20: return Array(sorted.prefix(20))
        case .all: return sorted
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if rounds.isEmpty {
                    EmptyStateView(
                        title: "No stats yet",
                        message: "Finish a round to see scoring, fairways, GIR, putting, and trends.",
                        systemImage: "chart.xyaxis.line"
                    )
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Picker("Window", selection: $window) {
                                ForEach(StatsWindow.allCases) { option in
                                    Text(option.title).tag(option)
                                }
                            }
                            .pickerStyle(.segmented)

                            let stats = StatsEngine.aggregate(rounds: filteredRounds)
                            NavigationLink {
                                GapAnalysisView()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Where am I losing strokes")
                                            .font(.headline)
                                        Text("Compare recent rounds with typical numbers for your target band.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                                .background(GolfTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("stats.gaps")
                            statsGrid(stats)
                            trendCharts
                        }
                        .padding(16)
                        .padding(.bottom, 108)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Stats")
        }
    }

    private func statsGrid(_ stats: AggregateStats) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(title: "Scoring avg", value: Formatters.oneDecimal(stats.scoringAverage), subtitle: "18-hole rounds")
            StatCard(title: "Vs par", value: stats.averageScoreVsPar.map(Formatters.vsPar) ?? "—")
            StatCard(title: "Fairways", value: Formatters.percent(stats.fairwayPercentage))
            StatCard(title: "GIR", value: Formatters.percent(stats.girPercentage))
            StatCard(title: "Putts / round", value: Formatters.oneDecimal(stats.puttsPerRound))
            StatCard(title: "Putts / GIR", value: Formatters.oneDecimal(stats.puttsPerGIR))
            StatCard(title: "3-putt rate", value: Formatters.percent(stats.threePuttRate))
            StatCard(title: "Up & down", value: Formatters.percent(stats.upAndDownPercentage))
            StatCard(title: "Sand saves", value: Formatters.percent(stats.sandSavePercentage))
            StatCard(title: "Penalties / rd", value: Formatters.oneDecimal(stats.penaltiesPerRound))
            StatCard(title: "Par 3 avg", value: Formatters.oneDecimal(stats.par3Average))
            StatCard(title: "Par 4 avg", value: Formatters.oneDecimal(stats.par4Average))
            StatCard(title: "Par 5 avg", value: Formatters.oneDecimal(stats.par5Average))
            StatCard(title: "Rounds", value: "\(stats.roundCount)", subtitle: "\(stats.holesPlayed) holes")
        }
    }

    private var trendCharts: some View {
        let points = StatsEngine.trend(rounds: filteredRounds)
        return VStack(alignment: .leading, spacing: 16) {
            chartCard(title: "Scoring trend") {
                Chart(points) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Score", point.scoringAverage)
                    )
                    .foregroundStyle(GolfTheme.fairway)
                    PointMark(
                        x: .value("Date", point.date),
                        y: .value("Score", point.scoringAverage)
                    )
                    .foregroundStyle(GolfTheme.fairway)
                    .symbolSize(60)
                }
                .chartYAxisLabel("18-hole score")
            }

            chartCard(title: "GIR %") {
                Chart(points) { point in
                    if let gir = point.girPercentage {
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("GIR", gir)
                        )
                        .foregroundStyle(.blue)
                        PointMark(
                            x: .value("Date", point.date),
                            y: .value("GIR", gir)
                        )
                        .foregroundStyle(.blue)
                        .symbolSize(60)
                    }
                }
                .chartYScale(domain: 0...100)
            }

            chartCard(title: "Fairways hit %") {
                Chart(points) { point in
                    if let fairways = point.fairwayPercentage {
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Fairways", fairways)
                        )
                        .foregroundStyle(GolfTheme.sand)
                        PointMark(
                            x: .value("Date", point.date),
                            y: .value("Fairways", fairways)
                        )
                        .foregroundStyle(GolfTheme.sand)
                        .symbolSize(60)
                    }
                }
                .chartYScale(domain: 0...100)
            }

            chartCard(title: "Putts") {
                Chart(points) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Putts", point.putts)
                    )
                    .foregroundStyle(.purple)
                    PointMark(
                        x: .value("Date", point.date),
                        y: .value("Putts", point.putts)
                    )
                    .foregroundStyle(.purple)
                    .symbolSize(60)
                }
            }
        }
    }

    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
                .frame(height: 180)
        }
        .padding(12)
        .background(GolfTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private enum StatsWindow: String, CaseIterable, Identifiable {
    case last5, last10, last20, all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .last5: return "Last 5"
        case .last10: return "Last 10"
        case .last20: return "Last 20"
        case .all: return "All"
        }
    }
}

import Foundation

public struct StatGap: Identifiable, Equatable, Sendable {
    public var id: String { stat.rawValue }
    public var stat: StatKey
    public var playerValue: Double
    public var targetTypical: Double
    public var betterTypical: Double
    public var bandSpread: Double
    public var distanceFromBetterBand: Double
    public var normalizedGap: Double
    public var explanation: String

    public init(
        stat: StatKey,
        playerValue: Double,
        targetTypical: Double,
        betterTypical: Double,
        bandSpread: Double,
        distanceFromBetterBand: Double,
        normalizedGap: Double,
        explanation: String
    ) {
        self.stat = stat
        self.playerValue = playerValue
        self.targetTypical = targetTypical
        self.betterTypical = betterTypical
        self.bandSpread = bandSpread
        self.distanceFromBetterBand = distanceFromBetterBand
        self.normalizedGap = normalizedGap
        self.explanation = explanation
    }
}

public struct GapReport: Equatable, Sendable {
    public var targetBand: Int
    public var betterBand: Int
    public var windowRoundCount: Int
    public var playerStats: AggregateStats
    public var rankedGaps: [StatGap]
    public var topGaps: [StatGap]

    public init(
        targetBand: Int,
        betterBand: Int,
        windowRoundCount: Int,
        playerStats: AggregateStats,
        rankedGaps: [StatGap],
        topGaps: [StatGap]
    ) {
        self.targetBand = targetBand
        self.betterBand = betterBand
        self.windowRoundCount = windowRoundCount
        self.playerStats = playerStats
        self.rankedGaps = rankedGaps
        self.topGaps = topGaps
    }
}

/// Ranks typical-benchmark gaps for the "where am I losing strokes" view.
///
/// Heuristic:
/// 1. Compare the golfer's recent window to the selected target band.
/// 2. Keep only stats where the golfer is worse than that band's typical value.
/// 3. Rank those gaps by distance from the next lower (better) band, divided by
///    the spread between the target band and that better band.
/// 4. Surface the top 2.
///
/// threePuttRate is the percent of holes with 3+ putts.
/// upAndDownPct is the percent of missed-GIR holes saved at par or better.
public enum GapEngine {
    public static func playerValue(_ stats: AggregateStats, for stat: StatKey) -> Double? {
        switch stat {
        case .scoringAvg: return stats.scoringAverage
        case .fairwaysPct: return stats.fairwayPercentage
        case .girPct: return stats.girPercentage
        case .puttsPerRound: return stats.puttsPerRound
        case .threePuttRate: return stats.threePuttRate
        case .upAndDownPct: return stats.upAndDownPercentage
        case .sandSavePct: return stats.sandSavePercentage
        case .penaltiesPerRound: return stats.penaltiesPerRound
        case .puttsPerGIR: return stats.puttsPerGIR
        }
    }

    public static func report(
        rounds: [Round],
        table: BenchmarkTable,
        targetBand: Int,
        window: Int = 10
    ) -> GapReport? {
        let completed = rounds.filter(\.isComplete).sorted { $0.date > $1.date }
        let windowed = Array(completed.prefix(max(window, 1)))
        guard !windowed.isEmpty, let target = table.band(targetBand) else { return nil }

        let better = table.nextBetterBand(than: targetBand) ?? target
        let spreadAnchor = table.nextBetterBand(than: targetBand) == nil
            ? (table.benchmarks.first { $0.band > targetBand } ?? target)
            : target
        let stats = StatsEngine.aggregate(rounds: windowed)
        let gaps = rankedGaps(player: stats, target: target, better: better, spreadAnchor: spreadAnchor)
        return GapReport(
            targetBand: target.band,
            betterBand: better.band,
            windowRoundCount: windowed.count,
            playerStats: stats,
            rankedGaps: gaps,
            topGaps: Array(gaps.prefix(2))
        )
    }

    public static func rankedGaps(
        player: AggregateStats,
        target: TypicalBenchmark,
        better: TypicalBenchmark,
        spreadAnchor: TypicalBenchmark? = nil
    ) -> [StatGap] {
        let anchor = spreadAnchor ?? target
        return StatKey.benchmarkStats.compactMap { stat in
            guard
                let playerValue = playerValue(player, for: stat),
                let targetTypical = target.value(for: stat),
                let betterTypical = better.value(for: stat),
                let anchorTypical = anchor.value(for: stat)
            else { return nil }

            let worseThanTarget = stat.higherIsBetter
                ? playerValue < targetTypical
                : playerValue > targetTypical
            guard worseThanTarget else { return nil }

            let spread = abs(betterTypical - anchorTypical)
            let distanceFromBetter = stat.higherIsBetter
                ? betterTypical - playerValue
                : playerValue - betterTypical
            let normalized = spread > 0 ? distanceFromBetter / spread : distanceFromBetter

            return StatGap(
                stat: stat,
                playerValue: playerValue,
                targetTypical: targetTypical,
                betterTypical: betterTypical,
                bandSpread: spread,
                distanceFromBetterBand: distanceFromBetter,
                normalizedGap: normalized,
                explanation: explanation(
                    stat: stat,
                    playerValue: playerValue,
                    targetTypical: targetTypical,
                    targetBand: target.band
                )
            )
        }
        .sorted { lhs, rhs in
            if lhs.normalizedGap == rhs.normalizedGap {
                return lhs.stat.rawValue < rhs.stat.rawValue
            }
            return lhs.normalizedGap > rhs.normalizedGap
        }
    }

    public static func explanation(
        stat: StatKey,
        playerValue: Double,
        targetTypical: Double,
        targetBand: Int
    ) -> String {
        let bandName = targetBand == 0 ? "scratch" : "\(targetBand)-handicap"
        let playerText = format(playerValue, stat: stat)
        let targetText = format(targetTypical, stat: stat)

        switch stat {
        case .girPct:
            return "You are hitting \(playerText) of greens versus a typical \(targetText) for a \(bandName) golfer. More greens usually means fewer recovery shots."
        case .fairwaysPct:
            return "You are hitting \(playerText) of fairways versus a typical \(targetText) for a \(bandName) golfer. Missed fairways make the next shot harder."
        case .upAndDownPct:
            return "You are saving \(playerText) of missed greens at par or better versus a typical \(targetText) for a \(bandName) golfer."
        case .threePuttRate:
            return "\(playerText) of your holes are 3-putts versus a typical \(targetText) for a \(bandName) golfer."
        case .puttsPerRound:
            return "You are averaging \(playerText) putts versus a typical \(targetText) for a \(bandName) golfer."
        case .sandSavePct:
            return "You are saving \(playerText) of sand holes versus a typical \(targetText) for a \(bandName) golfer."
        case .penaltiesPerRound:
            return "You are averaging \(playerText) penalty strokes versus a typical \(targetText) for a \(bandName) golfer."
        case .scoringAvg:
            return "You are averaging \(playerText) versus a typical \(targetText) for a \(bandName) golfer."
        case .puttsPerGIR:
            return "You are averaging \(playerText) putts per GIR versus a typical \(targetText)."
        }
    }

    private static func format(_ value: Double, stat: StatKey) -> String {
        if stat.isPercentage {
            return String(format: "%.0f%%", value)
        }
        return String(format: "%.1f", value)
    }
}

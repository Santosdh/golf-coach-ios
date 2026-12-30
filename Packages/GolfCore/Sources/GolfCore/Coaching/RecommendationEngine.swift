import Foundation

public struct DrillRecommendation: Equatable, Sendable, Identifiable {
    public var id: String { drill.id }
    public var drill: Drill
    public var stat: StatKey
    public var recommendedDifficulty: Int

    public init(drill: Drill, stat: StatKey, recommendedDifficulty: Int) {
        self.drill = drill
        self.stat = stat
        self.recommendedDifficulty = recommendedDifficulty
    }
}

public struct GapRecommendation: Equatable, Sendable, Identifiable {
    public var id: String { gap.stat.rawValue }
    public var gap: StatGap
    public var drills: [DrillRecommendation]

    public init(gap: StatGap, drills: [DrillRecommendation]) {
        self.gap = gap
        self.drills = drills
    }
}

/// Maps weak stats to drills.
///
/// Rules:
/// - Recommend 2 drills per gap.
/// - Lowest difficulty first.
/// - Promote to the next difficulty once the golfer hits a drill's success
///   metric in 3 sessions at the current difficulty for that stat.
/// - Fault drills are not stat-mapped.
public enum RecommendationEngine {
    public static let sessionsRequiredToPromote = 3

    public static func recommendations(
        for gaps: [StatGap],
        library: DrillLibrary,
        results: [DrillResult]
    ) -> [GapRecommendation] {
        gaps.map { gap in
            let drills = recommendedDrills(for: gap.stat, library: library, results: results)
            return GapRecommendation(gap: gap, drills: drills)
        }
    }

    public static func recommendedDrills(
        for stat: StatKey,
        library: DrillLibrary,
        results: [DrillResult]
    ) -> [DrillRecommendation] {
        let primary = sortedDrills(library.drills(for: stat))
        let related = relatedStats(for: stat).flatMap { library.drills(for: $0) }
        let candidates = uniqueDrills(primary + sortedDrills(related))
        guard !candidates.isEmpty else { return [] }

        let difficultySource = primary.isEmpty ? candidates : primary
        let difficulty = currentDifficulty(for: stat, drills: difficultySource, library: library, results: results)
        let atLevel = candidates.filter { $0.difficulty == difficulty }
        let higher = candidates.filter { $0.difficulty > difficulty }
        let lower = candidates.filter { $0.difficulty < difficulty }.reversed()
        let chosen = Array((atLevel + higher + lower).prefix(2))
        return chosen.map {
            DrillRecommendation(drill: $0, stat: stat, recommendedDifficulty: difficulty)
        }
    }

    public static func currentDifficulty(
        for stat: StatKey,
        drills: [Drill],
        library: DrillLibrary,
        results: [DrillResult]
    ) -> Int {
        let levels = Array(Set(drills.map(\.difficulty))).sorted()
        guard var current = levels.first else { return 1 }

        for level in levels {
            let successes = successfulSessionCount(
                stat: stat,
                difficulty: level,
                library: library,
                results: results
            )
            if successes >= sessionsRequiredToPromote, let next = levels.first(where: { $0 > level }) {
                current = next
            } else {
                current = level
                break
            }
        }
        return current
    }

    public static func successfulSessionCount(
        stat: StatKey,
        difficulty: Int,
        library: DrillLibrary,
        results: [DrillResult]
    ) -> Int {
        let drillIDs = Set(
            library.drills(for: stat)
                .filter { $0.difficulty == difficulty }
                .map(\.id)
        )
        return results.filter { drillIDs.contains($0.drillID) && $0.hitSuccessMetric }.count
    }

    public static func relatedStats(for stat: StatKey) -> [StatKey] {
        switch stat {
        case .threePuttRate: return [.puttsPerRound, .puttsPerGIR]
        case .puttsPerRound: return [.threePuttRate, .puttsPerGIR]
        case .puttsPerGIR: return [.threePuttRate, .puttsPerRound]
        case .sandSavePct: return [.upAndDownPct]
        case .scoringAvg: return [.girPct, .fairwaysPct]
        default: return []
        }
    }

    private static func sortedDrills(_ drills: [Drill]) -> [Drill] {
        drills.sorted { lhs, rhs in
            if lhs.difficulty == rhs.difficulty { return lhs.name < rhs.name }
            return lhs.difficulty < rhs.difficulty
        }
    }

    private static func uniqueDrills(_ drills: [Drill]) -> [Drill] {
        var seen = Set<String>()
        return drills.filter { seen.insert($0.id).inserted }
    }

    public static func makeResult(
        drill: Drill,
        sessionID: UUID,
        date: Date,
        makes: Int,
        attempts: Int
    ) -> DrillResult {
        DrillResult(
            drillID: drill.id,
            sessionID: sessionID,
            date: date,
            makes: makes,
            attempts: attempts,
            hitSuccessMetric: drill.parsedSuccess.isHit(makes: makes, attempts: attempts)
        )
    }
}

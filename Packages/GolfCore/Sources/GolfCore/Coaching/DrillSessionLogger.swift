import Foundation

public struct DrillLogEntry: Equatable, Sendable {
    public var session: PracticeSession
    public var result: DrillResult

    public init(session: PracticeSession, result: DrillResult) {
        self.session = session
        self.result = result
    }
}

/// Builds a practice session and drill result from the drill detail logger.
public enum DrillSessionLogger {
    public static func focus(forCategory category: String) -> PracticeFocus {
        switch category.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "driver": return .driver
        case "irons": return .irons
        case "wedges": return .wedges
        case "chipping": return .chipping
        case "putting": return .putting
        case "swing change", "swingchange", "swing_change": return .swingChange
        default: return .irons
        }
    }

    public static func lastUsedLocation(from sessions: [PracticeSession]) -> PracticeLocation {
        sessions.sorted { $0.date > $1.date }.first?.location ?? .range
    }

    public static func prefilledScore(for drill: Drill) -> (makes: Int, attempts: Int) {
        let metric = drill.parsedSuccess
        if metric.isParseable {
            return (0, metric.requiredAttempts)
        }
        return (0, 10)
    }

    public static func log(
        drill: Drill,
        makes: Int,
        attempts: Int,
        notes: String = "",
        location: PracticeLocation,
        durationMinutes: Int? = nil,
        date: Date = Date()
    ) -> DrillLogEntry {
        let session = PracticeSession(
            date: date,
            durationMinutes: durationMinutes,
            location: location,
            focus: focus(forCategory: drill.category),
            drillID: drill.id,
            repsMade: makes,
            repsAttempted: attempts,
            notes: notes
        )
        let result = RecommendationEngine.makeResult(
            drill: drill,
            sessionID: session.id,
            date: date,
            makes: makes,
            attempts: attempts
        )
        return DrillLogEntry(session: session, result: result)
    }
}

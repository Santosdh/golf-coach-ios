import Foundation

public enum PracticeLocation: String, Codable, CaseIterable, Sendable, Hashable {
    case range
    case home
    case course

    public var displayName: String {
        switch self {
        case .range: return "Range"
        case .home: return "Home"
        case .course: return "Course"
        }
    }
}

public enum PracticeFocus: String, Codable, CaseIterable, Sendable, Hashable {
    case driver
    case irons
    case wedges
    case chipping
    case putting
    case swingChange

    public var displayName: String {
        switch self {
        case .driver: return "Driver"
        case .irons: return "Irons"
        case .wedges: return "Wedges"
        case .chipping: return "Chipping"
        case .putting: return "Putting"
        case .swingChange: return "Swing change"
        }
    }
}

public struct PracticeSession: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var date: Date
    public var durationMinutes: Int?
    public var location: PracticeLocation
    public var focus: PracticeFocus
    public var drillID: String?
    public var repsMade: Int?
    public var repsAttempted: Int?
    public var notes: String

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        durationMinutes: Int? = nil,
        location: PracticeLocation,
        focus: PracticeFocus,
        drillID: String? = nil,
        repsMade: Int? = nil,
        repsAttempted: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.durationMinutes = durationMinutes
        self.location = location
        self.focus = focus
        self.drillID = drillID
        self.repsMade = repsMade
        self.repsAttempted = repsAttempted
        self.notes = notes
    }

    public var resultLabel: String? {
        guard let repsMade, let repsAttempted else { return nil }
        return "\(repsMade)/\(repsAttempted)"
    }
}

public struct DrillResult: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var drillID: String
    public var sessionID: UUID
    public var date: Date
    public var makes: Int
    public var attempts: Int
    public var hitSuccessMetric: Bool

    public init(
        id: UUID = UUID(),
        drillID: String,
        sessionID: UUID,
        date: Date,
        makes: Int,
        attempts: Int,
        hitSuccessMetric: Bool
    ) {
        self.id = id
        self.drillID = drillID
        self.sessionID = sessionID
        self.date = date
        self.makes = makes
        self.attempts = attempts
        self.hitSuccessMetric = hitSuccessMetric
    }

    public var successRate: Double? {
        guard attempts > 0 else { return nil }
        return Double(makes) / Double(attempts)
    }
}

public struct PracticeFocusTime: Identifiable, Equatable, Sendable {
    public var id: String { focus.rawValue }
    public var focus: PracticeFocus
    public var minutes: Int

    public init(focus: PracticeFocus, minutes: Int) {
        self.focus = focus
        self.minutes = minutes
    }
}

public enum PracticeStats {
    public static func timeByFocus(sessions: [PracticeSession]) -> [PracticeFocusTime] {
        PracticeFocus.allCases.compactMap { focus in
            let minutes = sessions.filter { $0.focus == focus }.reduce(0) { $0 + ($1.durationMinutes ?? 0) }
            return minutes > 0 ? PracticeFocusTime(focus: focus, minutes: minutes) : nil
        }
    }

    public static func successRate(results: [DrillResult], drillID: String) -> Double? {
        let matching = results.filter { $0.drillID == drillID }
        let attempts = matching.reduce(0) { $0 + $1.attempts }
        let makes = matching.reduce(0) { $0 + $1.makes }
        guard attempts > 0 else { return nil }
        return Double(makes) / Double(attempts)
    }
}

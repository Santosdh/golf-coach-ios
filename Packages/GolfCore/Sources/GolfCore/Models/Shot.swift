import Foundation

/// Source of a shot record. Later milestones fill this from CSV, video, or Watch.
public enum ShotSource: String, Codable, CaseIterable, Sendable, Hashable {
    case manual
    case launchMonitor
    case swingVideo
    case appleWatch
}

/// Optional shot-level record that later milestones attach to a ``Round``.
///
/// Milestone 1 stores no shots. The type exists so launch-monitor import, pose
/// analysis, ball-flight tracing, and Watch detection can share one Shot model
/// without rewriting ``HoleScore`` or ``Round``.
public struct Shot: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var roundID: UUID
    public var holeNumber: Int
    public var sequence: Int
    public var source: ShotSource
    public var club: String?
    public var lie: String?
    public var startDistanceYards: Double?
    public var carryYards: Double?
    public var totalYards: Double?
    public var ballSpeedMph: Double?
    public var clubSpeedMph: Double?
    public var launchAngleDegrees: Double?
    public var spinRpm: Double?
    public var recordedAt: Date?

    public init(
        id: UUID = UUID(),
        roundID: UUID,
        holeNumber: Int,
        sequence: Int,
        source: ShotSource,
        club: String? = nil,
        lie: String? = nil,
        startDistanceYards: Double? = nil,
        carryYards: Double? = nil,
        totalYards: Double? = nil,
        ballSpeedMph: Double? = nil,
        clubSpeedMph: Double? = nil,
        launchAngleDegrees: Double? = nil,
        spinRpm: Double? = nil,
        recordedAt: Date? = nil
    ) {
        self.id = id
        self.roundID = roundID
        self.holeNumber = holeNumber
        self.sequence = sequence
        self.source = source
        self.club = club
        self.lie = lie
        self.startDistanceYards = startDistanceYards
        self.carryYards = carryYards
        self.totalYards = totalYards
        self.ballSpeedMph = ballSpeedMph
        self.clubSpeedMph = clubSpeedMph
        self.launchAngleDegrees = launchAngleDegrees
        self.spinRpm = spinRpm
        self.recordedAt = recordedAt
    }
}

import Foundation

public enum RoundStatus: String, Codable, CaseIterable, Sendable, Hashable {
    case inProgress
    case completed
}

/// A played round. Course name, tee, rating, slope, and hole layout are snapshotted
/// so later course edits do not rewrite history.
public struct Round: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var date: Date
    public var courseID: UUID
    public var courseName: String
    public var teeName: String
    public var courseRating: Double
    public var slope: Int
    public var conditions: String
    public var notes: String
    public var status: RoundStatus
    public var holes: [HoleScore]
    /// Snapshot of pars and stroke indexes at the time of play.
    public var layout: [HoleDefinition]
    /// Reserved for later milestones. Empty in M1.
    public var shots: [Shot]

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        courseID: UUID,
        courseName: String,
        teeName: String,
        courseRating: Double,
        slope: Int,
        conditions: String = "",
        notes: String = "",
        status: RoundStatus = .inProgress,
        holes: [HoleScore],
        layout: [HoleDefinition],
        shots: [Shot] = []
    ) {
        self.id = id
        self.date = date
        self.courseID = courseID
        self.courseName = courseName
        self.teeName = teeName
        self.courseRating = courseRating
        self.slope = slope
        self.conditions = conditions
        self.notes = notes
        self.status = status
        self.holes = holes.sorted { $0.holeNumber < $1.holeNumber }
        self.layout = layout.sorted { $0.number < $1.number }
        self.shots = shots
    }

    public var holeCount: Int { holes.count }

    public var isEighteenHole: Bool { holes.count == 18 }

    public var isNineHole: Bool { holes.count == 9 }

    public var isComplete: Bool {
        status == .completed && holes.count == layout.count && !holes.isEmpty
    }

    public var grossScore: Int {
        holes.reduce(0) { $0 + $1.score }
    }

    public var totalPar: Int {
        holes.reduce(0) { $0 + $1.par }
    }

    public var scoreVsPar: Int { grossScore - totalPar }

    public var totalPutts: Int {
        holes.reduce(0) { $0 + $1.putts }
    }

    public var totalPenalties: Int {
        holes.reduce(0) { $0 + $1.penaltyStrokes }
    }

    public func hole(number: Int) -> HoleScore? {
        holes.first { $0.holeNumber == number }
    }

    public func strokeIndex(forHole number: Int) -> Int {
        if let index = layout.first(where: { $0.number == number })?.strokeIndex, index > 0 {
            return index
        }
        return number
    }

    public static func start(
        course: Course,
        tee: TeeSet,
        date: Date = Date(),
        conditions: String = "",
        notes: String = ""
    ) -> Round {
        let holes = course.holes.map { HoleScore.blank(holeNumber: $0.number, par: $0.par) }
        return Round(
            date: date,
            courseID: course.id,
            courseName: course.name,
            teeName: tee.name,
            courseRating: tee.courseRating,
            slope: tee.slope,
            conditions: conditions,
            notes: notes,
            status: .inProgress,
            holes: holes,
            layout: course.holes
        )
    }
}

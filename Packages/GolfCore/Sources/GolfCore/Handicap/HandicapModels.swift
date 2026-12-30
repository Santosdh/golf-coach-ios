import Foundation

/// One posted score differential used by the unofficial handicap engine.
public struct ScoreDifferential: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var roundID: UUID
    public var date: Date
    public var courseName: String
    public var teeName: String
    public var grossScore: Int
    public var adjustedGrossScore: Int
    public var courseRating: Double
    public var slope: Int
    public var differential: Double
    public var handicapIndexBeforeRound: Double?
    public var usedParPlusFiveCap: Bool

    public init(
        id: UUID = UUID(),
        roundID: UUID,
        date: Date,
        courseName: String,
        teeName: String,
        grossScore: Int,
        adjustedGrossScore: Int,
        courseRating: Double,
        slope: Int,
        differential: Double,
        handicapIndexBeforeRound: Double?,
        usedParPlusFiveCap: Bool
    ) {
        self.id = id
        self.roundID = roundID
        self.date = date
        self.courseName = courseName
        self.teeName = teeName
        self.grossScore = grossScore
        self.adjustedGrossScore = adjustedGrossScore
        self.courseRating = courseRating
        self.slope = slope
        self.differential = differential
        self.handicapIndexBeforeRound = handicapIndexBeforeRound
        self.usedParPlusFiveCap = usedParPlusFiveCap
    }
}

/// How the unofficial index was produced from the current scoring record.
public struct HandicapIndexResult: Equatable, Sendable {
    public var index: Double?
    public var differentialsUsed: Int
    public var differentialsAvailable: Int
    public var adjustment: Double
    public var scoringRecordCount: Int
    public var needsMoreRounds: Bool

    public init(
        index: Double?,
        differentialsUsed: Int,
        differentialsAvailable: Int,
        adjustment: Double,
        scoringRecordCount: Int,
        needsMoreRounds: Bool
    ) {
        self.index = index
        self.differentialsUsed = differentialsUsed
        self.differentialsAvailable = differentialsAvailable
        self.adjustment = adjustment
        self.scoringRecordCount = scoringRecordCount
        self.needsMoreRounds = needsMoreRounds
    }

    public static let empty = HandicapIndexResult(
        index: nil,
        differentialsUsed: 0,
        differentialsAvailable: 0,
        adjustment: 0,
        scoringRecordCount: 0,
        needsMoreRounds: true
    )
}

public struct HandicapHistoryPoint: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var date: Date
    public var index: Double
    public var differential: Double

    public init(id: UUID = UUID(), date: Date, index: Double, differential: Double) {
        self.id = id
        self.date = date
        self.index = index
        self.differential = differential
    }
}

public struct HandicapSnapshot: Equatable, Sendable {
    public var differentials: [ScoreDifferential]
    public var current: HandicapIndexResult
    public var history: [HandicapHistoryPoint]

    public init(
        differentials: [ScoreDifferential],
        current: HandicapIndexResult,
        history: [HandicapHistoryPoint]
    ) {
        self.differentials = differentials
        self.current = current
        self.history = history
    }
}

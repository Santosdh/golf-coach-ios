import Foundation

/// Combined statistics across a set of completed rounds.
public struct AggregateStats: Equatable, Sendable {
    public var roundCount: Int
    public var eighteenHoleRoundCount: Int
    public var holesPlayed: Int
    public var scoringAverage: Double?
    public var averageScoreVsPar: Double?
    public var fairwayPercentage: Double?
    public var girPercentage: Double?
    public var puttsPerRound: Double?
    public var puttsPerGIR: Double?
    public var threePuttRate: Double?
    public var upAndDownPercentage: Double?
    public var sandSavePercentage: Double?
    public var penaltiesPerRound: Double?
    public var par3Average: Double?
    public var par4Average: Double?
    public var par5Average: Double?

    public init(
        roundCount: Int = 0,
        eighteenHoleRoundCount: Int = 0,
        holesPlayed: Int = 0,
        scoringAverage: Double? = nil,
        averageScoreVsPar: Double? = nil,
        fairwayPercentage: Double? = nil,
        girPercentage: Double? = nil,
        puttsPerRound: Double? = nil,
        puttsPerGIR: Double? = nil,
        threePuttRate: Double? = nil,
        upAndDownPercentage: Double? = nil,
        sandSavePercentage: Double? = nil,
        penaltiesPerRound: Double? = nil,
        par3Average: Double? = nil,
        par4Average: Double? = nil,
        par5Average: Double? = nil
    ) {
        self.roundCount = roundCount
        self.eighteenHoleRoundCount = eighteenHoleRoundCount
        self.holesPlayed = holesPlayed
        self.scoringAverage = scoringAverage
        self.averageScoreVsPar = averageScoreVsPar
        self.fairwayPercentage = fairwayPercentage
        self.girPercentage = girPercentage
        self.puttsPerRound = puttsPerRound
        self.puttsPerGIR = puttsPerGIR
        self.threePuttRate = threePuttRate
        self.upAndDownPercentage = upAndDownPercentage
        self.sandSavePercentage = sandSavePercentage
        self.penaltiesPerRound = penaltiesPerRound
        self.par3Average = par3Average
        self.par4Average = par4Average
        self.par5Average = par5Average
    }
}

/// One point on a trend chart, derived from a completed round.
public struct TrendPoint: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var date: Date
    public var scoringAverage: Double
    public var scoreVsPar: Double
    public var fairwayPercentage: Double?
    public var girPercentage: Double?
    public var putts: Double
    public var puttsPerGIR: Double?

    public init(
        id: UUID,
        date: Date,
        scoringAverage: Double,
        scoreVsPar: Double,
        fairwayPercentage: Double?,
        girPercentage: Double?,
        putts: Double,
        puttsPerGIR: Double?
    ) {
        self.id = id
        self.date = date
        self.scoringAverage = scoringAverage
        self.scoreVsPar = scoreVsPar
        self.fairwayPercentage = fairwayPercentage
        self.girPercentage = girPercentage
        self.putts = putts
        self.puttsPerGIR = puttsPerGIR
    }
}

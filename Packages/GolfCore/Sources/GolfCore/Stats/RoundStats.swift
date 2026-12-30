import Foundation

/// Derived statistics for a single round. All values come from raw hole scores.
public struct RoundStats: Equatable, Sendable {
    public var holesPlayed: Int
    public var grossScore: Int
    public var totalPar: Int
    public var scoreVsPar: Int
    public var fairwaysHit: Int
    public var fairwaysPossible: Int
    public var greensInRegulation: Int
    public var putts: Int
    public var puttsOnGIR: Int
    public var threePutts: Int
    public var missedGIR: Int
    public var upAndDowns: Int
    public var sandHoles: Int
    public var sandSaves: Int
    public var penaltyStrokes: Int
    public var par3Holes: Int
    public var par3Strokes: Int
    public var par4Holes: Int
    public var par4Strokes: Int
    public var par5Holes: Int
    public var par5Strokes: Int

    public init(
        holesPlayed: Int = 0,
        grossScore: Int = 0,
        totalPar: Int = 0,
        scoreVsPar: Int = 0,
        fairwaysHit: Int = 0,
        fairwaysPossible: Int = 0,
        greensInRegulation: Int = 0,
        putts: Int = 0,
        puttsOnGIR: Int = 0,
        threePutts: Int = 0,
        missedGIR: Int = 0,
        upAndDowns: Int = 0,
        sandHoles: Int = 0,
        sandSaves: Int = 0,
        penaltyStrokes: Int = 0,
        par3Holes: Int = 0,
        par3Strokes: Int = 0,
        par4Holes: Int = 0,
        par4Strokes: Int = 0,
        par5Holes: Int = 0,
        par5Strokes: Int = 0
    ) {
        self.holesPlayed = holesPlayed
        self.grossScore = grossScore
        self.totalPar = totalPar
        self.scoreVsPar = scoreVsPar
        self.fairwaysHit = fairwaysHit
        self.fairwaysPossible = fairwaysPossible
        self.greensInRegulation = greensInRegulation
        self.putts = putts
        self.puttsOnGIR = puttsOnGIR
        self.threePutts = threePutts
        self.missedGIR = missedGIR
        self.upAndDowns = upAndDowns
        self.sandHoles = sandHoles
        self.sandSaves = sandSaves
        self.penaltyStrokes = penaltyStrokes
        self.par3Holes = par3Holes
        self.par3Strokes = par3Strokes
        self.par4Holes = par4Holes
        self.par4Strokes = par4Strokes
        self.par5Holes = par5Holes
        self.par5Strokes = par5Strokes
    }

    public var fairwayPercentage: Double? {
        StatsMath.percentage(fairwaysHit, of: fairwaysPossible)
    }

    public var girPercentage: Double? {
        StatsMath.percentage(greensInRegulation, of: holesPlayed)
    }

    public var puttsPerGIR: Double? {
        StatsMath.average(puttsOnGIR, count: greensInRegulation)
    }

    public var threePuttRate: Double? {
        StatsMath.percentage(threePutts, of: holesPlayed)
    }

    public var upAndDownPercentage: Double? {
        StatsMath.percentage(upAndDowns, of: missedGIR)
    }

    public var sandSavePercentage: Double? {
        StatsMath.percentage(sandSaves, of: sandHoles)
    }

    public var par3Average: Double? {
        StatsMath.average(par3Strokes, count: par3Holes)
    }

    public var par4Average: Double? {
        StatsMath.average(par4Strokes, count: par4Holes)
    }

    public var par5Average: Double? {
        StatsMath.average(par5Strokes, count: par5Holes)
    }
}

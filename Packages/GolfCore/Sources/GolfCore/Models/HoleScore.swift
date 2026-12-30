import Foundation

/// Raw per-hole scoring data. Totals and percentages are always derived from these fields.
public struct HoleScore: Identifiable, Codable, Hashable, Sendable {
    public var id: Int { holeNumber }
    public var holeNumber: Int
    public var par: Int
    /// Gross strokes on the hole, including penalty strokes.
    public var score: Int
    public var putts: Int
    public var fairway: FairwayResult
    public var gir: Bool
    public var penaltyStrokes: Int
    public var sandShots: Int
    /// Distance of the first putt in feet, when the player records it.
    public var firstPuttDistanceFeet: Int?

    public init(
        holeNumber: Int,
        par: Int,
        score: Int,
        putts: Int,
        fairway: FairwayResult,
        gir: Bool,
        penaltyStrokes: Int = 0,
        sandShots: Int = 0,
        firstPuttDistanceFeet: Int? = nil
    ) {
        self.holeNumber = holeNumber
        self.par = par
        self.score = score
        self.putts = putts
        self.fairway = fairway
        self.gir = gir
        self.penaltyStrokes = penaltyStrokes
        self.sandShots = sandShots
        self.firstPuttDistanceFeet = firstPuttDistanceFeet
    }

    public var scoreVsPar: Int { score - par }

    public var isPar3: Bool { par == 3 }

    /// Suggested GIR from score and putts: reached the green in par − 2 strokes.
    public static func suggestedGIR(score: Int, putts: Int, par: Int) -> Bool {
        (score - putts) <= (par - 2)
    }

    public static func defaultFairway(forPar par: Int) -> FairwayResult {
        par == 3 ? .notApplicable : .hit
    }

    public static func blank(holeNumber: Int, par: Int) -> HoleScore {
        HoleScore(
            holeNumber: holeNumber,
            par: par,
            score: par,
            putts: 2,
            fairway: defaultFairway(forPar: par),
            gir: true,
            penaltyStrokes: 0,
            sandShots: 0,
            firstPuttDistanceFeet: nil
        )
    }
}

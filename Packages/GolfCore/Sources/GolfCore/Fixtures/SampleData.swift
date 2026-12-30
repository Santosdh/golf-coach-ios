import Foundation

/// Deterministic sample courses and rounds for tests and SwiftUI previews.
public enum SampleData {
    public static let pineValleyID = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-000000000001")!
    public static let whiteTeeID = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-000000000002")!
    public static let blueTeeID = UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-000000000003")!

    /// Par 72, stroke indexes 1...18, two tee sets.
    public static var pineValley: Course {
        Course(
            id: pineValleyID,
            name: "Pine Valley Municipal",
            tees: [
                TeeSet(id: whiteTeeID, name: "White", courseRating: 70.2, slope: 124, yardage: 6400),
                TeeSet(id: blueTeeID, name: "Blue", courseRating: 72.1, slope: 131, yardage: 6800),
            ],
            holes: standardEighteen
        )
    }

    public static var standardEighteen: [HoleDefinition] {
        let pars = [4, 4, 3, 5, 4, 4, 3, 4, 5, 4, 3, 4, 5, 4, 4, 3, 5, 4]
        return pars.enumerated().map { offset, par in
            HoleDefinition(number: offset + 1, par: par, strokeIndex: offset + 1)
        }
    }

    public static var nineHoleLoop: Course {
        Course(
            name: "Lakeside Nine",
            tees: [TeeSet(name: "White", courseRating: 35.1, slope: 118, yardage: 3100)],
            holes: (1...9).map { HoleDefinition(number: $0, par: $0 == 3 || $0 == 7 ? 3 : ($0 == 5 || $0 == 9 ? 5 : 4), strokeIndex: $0) }
        )
    }

    /// Neutral 18-hole course: rating 72.0, slope 113, so differential equals AGS − 72.
    public static var rating72Slope113: Course {
        Course(
            name: "Neutral Links",
            tees: [TeeSet(name: "White", courseRating: 72.0, slope: 113)],
            holes: standardEighteen
        )
    }

    public static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.year = year
        components.month = month
        components.day = day
        return components.date ?? Date(timeIntervalSince1970: 0)
    }

    /// Builds a completed 18-hole round. `scores` must contain 18 values.
    public static func round(
        id: UUID = UUID(),
        course: Course = SampleData.rating72Slope113,
        teeName: String = "White",
        date: Date,
        scores: [Int],
        putts: [Int]? = nil,
        gir: [Bool]? = nil,
        fairways: [FairwayResult]? = nil,
        penalties: [Int]? = nil,
        sand: [Int]? = nil,
        status: RoundStatus = .completed
    ) -> Round {
        precondition(scores.count == course.holes.count)
        let tee = course.tee(named: teeName) ?? course.tees[0]
        let holes: [HoleScore] = course.holes.enumerated().map { offset, definition in
            let score = scores[offset]
            let holePutts = putts?[offset] ?? 2
            let holeGIR = gir?[offset] ?? HoleScore.suggestedGIR(score: score, putts: holePutts, par: definition.par)
            let fairway: FairwayResult
            if definition.par == 3 {
                fairway = .notApplicable
            } else {
                fairway = fairways?[offset] ?? .hit
            }
            return HoleScore(
                holeNumber: definition.number,
                par: definition.par,
                score: score,
                putts: holePutts,
                fairway: fairway,
                gir: holeGIR,
                penaltyStrokes: penalties?[offset] ?? 0,
                sandShots: sand?[offset] ?? 0
            )
        }
        return Round(
            id: id,
            date: date,
            courseID: course.id,
            courseName: course.name,
            teeName: tee.name,
            courseRating: tee.courseRating,
            slope: tee.slope,
            status: status,
            holes: holes,
            layout: course.holes
        )
    }

    /// Even-par round with typical amateur stats.
    public static var evenParRound: Round {
        round(
            date: date(2026, 4, 12),
            scores: [4, 4, 3, 5, 4, 4, 3, 4, 5, 4, 3, 4, 5, 4, 4, 3, 5, 4],
            putts: Array(repeating: 2, count: 18),
            gir: Array(repeating: true, count: 18),
            fairways: [
                .hit, .hit, .notApplicable, .hit, .left, .hit, .notApplicable, .right, .hit,
                .hit, .notApplicable, .hit, .short, .hit, .left, .notApplicable, .hit, .hit,
            ]
        )
    }

    /// 90-shooter with mixed misses, used as a stats fixture.
    public static var ninetyRound: Round {
        // Gross 90. Mix of bogeys, a double, two 3-putts, missed fairways, sand, penalties.
        let scores = [5, 5, 3, 6, 5, 4, 4, 5, 6, 5, 3, 6, 5, 5, 4, 4, 6, 9]
        let putts =   [2, 2, 2, 2, 2, 1, 2, 2, 3, 2, 1, 2, 2, 2, 2, 3, 2, 2]
        let gir =     [false, false, true, false, false, true, false, false, false, false, true, false, true, false, true, false, false, false]
        let fairways: [FairwayResult] = [
            .hit, .left, .notApplicable, .hit, .right, .hit, .notApplicable, .short, .hit,
            .left, .notApplicable, .right, .hit, .hit, .short, .notApplicable, .left, .right,
        ]
        let penalties = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 2]
        let sand =      [0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0]
        return round(
            date: date(2026, 5, 3),
            scores: scores,
            putts: putts,
            gir: gir,
            fairways: fairways,
            penalties: penalties,
            sand: sand
        )
    }

    /// Blow-up holes used to test net double bogey / par+5 caps.
    public static var blowUpRound: Round {
        var scores = Array(repeating: 4, count: 18)
        // Pars: 4,4,3,5,4,4,3,4,5,4,3,4,5,4,4,3,5,4
        scores[0] = 10 // par 4, par+5 = 9
        scores[2] = 9  // par 3, par+5 = 8
        scores[17] = 12
        return round(date: date(2026, 3, 1), scores: scores)
    }
}

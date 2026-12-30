import Foundation
import GolfCore
import SwiftData

enum DemoDataSeeder {
    static func seedIfNeeded(container: ModelContainer) {
        guard ProcessInfo.processInfo.arguments.contains("-seedDemoData") else { return }
        let context = ModelContext(container)
        let existingRounds = (try? context.fetch(FetchDescriptor<RoundEntity>())) ?? []
        guard existingRounds.isEmpty else { return }

        let course = SampleData.pineValley
        context.insert(GolfMapping.makeCourseEntity(from: course))

        let tee = course.tees[0]
        for offset in 0..<6 {
            var round = Round.start(
                course: course,
                tee: tee,
                date: Calendar.current.date(byAdding: .day, value: -offset * 3, to: Date()) ?? Date()
            )
            round.status = .completed
            round.holes = round.holes.map { hole in
                var scored = hole
                scored.score = hole.par + 2
                scored.putts = hole.holeNumber.isMultiple(of: 3) ? 3 : 2
                scored.gir = false
                scored.fairway = hole.par == 3 ? .notApplicable : .left
                scored.sandShots = hole.holeNumber == 4 ? 1 : 0
                scored.penaltyStrokes = hole.holeNumber == 18 ? 1 : 0
                return scored
            }
            context.insert(GolfMapping.makeRoundEntity(from: round))
        }

        let sessions = [
            PracticeSession(durationMinutes: 40, location: .range, focus: .driver, drillID: "gate-start-line-drill", repsMade: 6, repsAttempted: 10, notes: "Start line still leaking right."),
            PracticeSession(durationMinutes: 25, location: .home, focus: .putting, drillID: "putting-gate-stroke", repsMade: 16, repsAttempted: 20, notes: "Gate work at home."),
            PracticeSession(durationMinutes: 30, location: .course, focus: .chipping, drillID: "chipping-landing-spot", repsMade: 12, repsAttempted: 20, notes: "Landing spot drill after the round."),
        ]
        for session in sessions {
            context.insert(PracticeMapping.entity(from: session))
            if let drillID = session.drillID,
               let drill = CoachingCatalog.drills.drill(id: drillID),
               let makes = session.repsMade,
               let attempts = session.repsAttempted {
                let result = RecommendationEngine.makeResult(
                    drill: drill,
                    sessionID: session.id,
                    date: session.date,
                    makes: makes,
                    attempts: attempts
                )
                context.insert(
                    DrillResultEntity(
                        id: result.id,
                        drillID: result.drillID,
                        sessionID: result.sessionID,
                        date: result.date,
                        makes: result.makes,
                        attempts: result.attempts,
                        hitSuccessMetric: result.hitSuccessMetric
                    )
                )
            }
        }

        _ = SettingsStore.current(in: context)
        try? context.save()
    }
}

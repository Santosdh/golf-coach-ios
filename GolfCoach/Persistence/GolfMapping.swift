import Foundation
import GolfCore
import SwiftData

enum GolfMapping {
    static func course(from entity: CourseEntity) -> Course {
        Course(
            id: entity.id,
            name: entity.name,
            tees: entity.tees
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
                .map {
                    TeeSet(
                        id: $0.id,
                        name: $0.name,
                        courseRating: $0.courseRating,
                        slope: $0.slope,
                        yardage: $0.yardage
                    )
                },
            holes: entity.holes
                .sorted { $0.number < $1.number }
                .map { HoleDefinition(number: $0.number, par: $0.par, strokeIndex: $0.strokeIndex) }
        )
    }

    static func apply(_ course: Course, to entity: CourseEntity, in context: ModelContext) {
        entity.name = course.name
        entity.tees.forEach { context.delete($0) }
        entity.holes.forEach { context.delete($0) }
        entity.tees = course.tees.map {
            let tee = TeeEntity(
                id: $0.id,
                name: $0.name,
                courseRating: $0.courseRating,
                slope: $0.slope,
                yardage: $0.yardage
            )
            tee.course = entity
            return tee
        }
        entity.holes = course.holes.map {
            let hole = HoleLayoutEntity(number: $0.number, par: $0.par, strokeIndex: $0.strokeIndex)
            hole.course = entity
            return hole
        }
    }

    static func makeCourseEntity(from course: Course) -> CourseEntity {
        let entity = CourseEntity(id: course.id, name: course.name)
        entity.tees = course.tees.map {
            let tee = TeeEntity(
                id: $0.id,
                name: $0.name,
                courseRating: $0.courseRating,
                slope: $0.slope,
                yardage: $0.yardage
            )
            tee.course = entity
            return tee
        }
        entity.holes = course.holes.map {
            let hole = HoleLayoutEntity(number: $0.number, par: $0.par, strokeIndex: $0.strokeIndex)
            hole.course = entity
            return hole
        }
        return entity
    }

    static func round(from entity: RoundEntity) -> Round {
        let layout = (try? JSONDecoder().decode([HoleDefinition].self, from: entity.layoutJSON)) ?? []
        return Round(
            id: entity.id,
            date: entity.date,
            courseID: entity.courseID,
            courseName: entity.courseName,
            teeName: entity.teeName,
            courseRating: entity.courseRating,
            slope: entity.slope,
            conditions: entity.conditions,
            notes: entity.notes,
            status: RoundStatus(rawValue: entity.statusRaw) ?? .inProgress,
            holes: entity.holes
                .sorted { $0.holeNumber < $1.holeNumber }
                .map {
                    HoleScore(
                        holeNumber: $0.holeNumber,
                        par: $0.par,
                        score: $0.score,
                        putts: $0.putts,
                        fairway: FairwayResult(rawValue: $0.fairwayRaw) ?? .notApplicable,
                        gir: $0.gir,
                        penaltyStrokes: $0.penaltyStrokes,
                        sandShots: $0.sandShots,
                        firstPuttDistanceFeet: $0.firstPuttDistanceFeet
                    )
                },
            layout: layout
        )
    }

    static func makeRoundEntity(from round: Round) -> RoundEntity {
        let layoutJSON = (try? JSONEncoder().encode(round.layout)) ?? Data()
        let entity = RoundEntity(
            id: round.id,
            date: round.date,
            courseID: round.courseID,
            courseName: round.courseName,
            teeName: round.teeName,
            courseRating: round.courseRating,
            slope: round.slope,
            conditions: round.conditions,
            notes: round.notes,
            statusRaw: round.status.rawValue,
            layoutJSON: layoutJSON
        )
        entity.holes = round.holes.map { hole in
            let score = HoleScoreEntity(
                holeNumber: hole.holeNumber,
                par: hole.par,
                score: hole.score,
                putts: hole.putts,
                fairwayRaw: hole.fairway.rawValue,
                gir: hole.gir,
                penaltyStrokes: hole.penaltyStrokes,
                sandShots: hole.sandShots,
                firstPuttDistanceFeet: hole.firstPuttDistanceFeet
            )
            score.round = entity
            return score
        }
        return entity
    }

    static func apply(_ round: Round, to entity: RoundEntity) {
        entity.date = round.date
        entity.courseName = round.courseName
        entity.teeName = round.teeName
        entity.courseRating = round.courseRating
        entity.slope = round.slope
        entity.conditions = round.conditions
        entity.notes = round.notes
        entity.statusRaw = round.status.rawValue
        entity.layoutJSON = (try? JSONEncoder().encode(round.layout)) ?? entity.layoutJSON

        for hole in round.holes {
            if let existing = entity.holes.first(where: { $0.holeNumber == hole.holeNumber }) {
                existing.par = hole.par
                existing.score = hole.score
                existing.putts = hole.putts
                existing.fairwayRaw = hole.fairway.rawValue
                existing.gir = hole.gir
                existing.penaltyStrokes = hole.penaltyStrokes
                existing.sandShots = hole.sandShots
                existing.firstPuttDistanceFeet = hole.firstPuttDistanceFeet
            }
        }
    }
}

enum PracticeMapping {
    static func session(from entity: PracticeSessionEntity) -> PracticeSession {
        PracticeSession(
            id: entity.id,
            date: entity.date,
            durationMinutes: entity.durationMinutes,
            location: PracticeLocation(rawValue: entity.locationRaw) ?? .range,
            focus: PracticeFocus(rawValue: entity.focusRaw) ?? .irons,
            drillID: entity.drillID,
            repsMade: entity.repsMade,
            repsAttempted: entity.repsAttempted,
            notes: entity.notes
        )
    }

    static func entity(from session: PracticeSession) -> PracticeSessionEntity {
        PracticeSessionEntity(
            id: session.id,
            date: session.date,
            durationMinutes: session.durationMinutes,
            locationRaw: session.location.rawValue,
            focusRaw: session.focus.rawValue,
            drillID: session.drillID,
            repsMade: session.repsMade,
            repsAttempted: session.repsAttempted,
            notes: session.notes
        )
    }

    static func apply(_ session: PracticeSession, to entity: PracticeSessionEntity) {
        entity.date = session.date
        entity.durationMinutes = session.durationMinutes
        entity.locationRaw = session.location.rawValue
        entity.focusRaw = session.focus.rawValue
        entity.drillID = session.drillID
        entity.repsMade = session.repsMade
        entity.repsAttempted = session.repsAttempted
        entity.notes = session.notes
    }

    static func result(from entity: DrillResultEntity) -> DrillResult {
        DrillResult(
            id: entity.id,
            drillID: entity.drillID,
            sessionID: entity.sessionID,
            date: entity.date,
            makes: entity.makes,
            attempts: entity.attempts,
            hitSuccessMetric: entity.hitSuccessMetric
        )
    }
}

enum SettingsStore {
    static func current(in context: ModelContext) -> GolferSettingsEntity {
        let descriptor = FetchDescriptor<GolferSettingsEntity>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let created = GolferSettingsEntity()
        context.insert(created)
        try? context.save()
        return created
    }

    static func overrides(from settings: GolferSettingsEntity) -> [TypicalBenchmark] {
        guard !settings.benchmarkOverridesJSON.isEmpty else { return [] }
        return (try? JSONDecoder().decode([TypicalBenchmark].self, from: settings.benchmarkOverridesJSON)) ?? []
    }

    static func saveOverrides(_ overrides: [TypicalBenchmark], to settings: GolferSettingsEntity) {
        settings.benchmarkOverridesJSON = (try? JSONEncoder().encode(overrides)) ?? Data()
    }
}

enum CoachingCatalog {
    static let benchmarks: BenchmarkTable = (try? SeedData.loadBenchmarks()) ?? BenchmarkTable(benchmarks: [])
    static let drills: DrillLibrary = (try? SeedData.loadDrills()) ?? DrillLibrary(drills: [])

    static func table(using settings: GolferSettingsEntity) -> BenchmarkTable {
        benchmarks.applyingOverrides(SettingsStore.overrides(from: settings))
    }
}

enum RoundStore {
    static func allRounds(in context: ModelContext) -> [Round] {
        let descriptor = FetchDescriptor<RoundEntity>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map(GolfMapping.round(from:))
    }

    static func allCourses(in context: ModelContext) -> [Course] {
        let descriptor = FetchDescriptor<CourseEntity>(sortBy: [SortDescriptor(\.name)])
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map(GolfMapping.course(from:))
    }
}

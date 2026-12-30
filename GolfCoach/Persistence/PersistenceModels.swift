import Foundation
import GolfCore
import SwiftData

@Model
final class CourseEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    @Relationship(deleteRule: .cascade, inverse: \TeeEntity.course)
    var tees: [TeeEntity]
    @Relationship(deleteRule: .cascade, inverse: \HoleLayoutEntity.course)
    var holes: [HoleLayoutEntity]

    init(id: UUID = UUID(), name: String, tees: [TeeEntity] = [], holes: [HoleLayoutEntity] = []) {
        self.id = id
        self.name = name
        self.tees = tees
        self.holes = holes
    }
}

@Model
final class TeeEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var courseRating: Double
    var slope: Int
    var yardage: Int?
    var course: CourseEntity?

    init(id: UUID = UUID(), name: String, courseRating: Double, slope: Int, yardage: Int? = nil) {
        self.id = id
        self.name = name
        self.courseRating = courseRating
        self.slope = slope
        self.yardage = yardage
    }
}

@Model
final class HoleLayoutEntity {
    var number: Int
    var par: Int
    var strokeIndex: Int?
    var course: CourseEntity?

    init(number: Int, par: Int, strokeIndex: Int? = nil) {
        self.number = number
        self.par = par
        self.strokeIndex = strokeIndex
    }
}

@Model
final class RoundEntity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var courseID: UUID
    var courseName: String
    var teeName: String
    var courseRating: Double
    var slope: Int
    var conditions: String
    var notes: String
    var statusRaw: String
    var layoutJSON: Data
    @Relationship(deleteRule: .cascade, inverse: \HoleScoreEntity.round)
    var holes: [HoleScoreEntity]

    init(
        id: UUID = UUID(),
        date: Date,
        courseID: UUID,
        courseName: String,
        teeName: String,
        courseRating: Double,
        slope: Int,
        conditions: String,
        notes: String,
        statusRaw: String,
        layoutJSON: Data,
        holes: [HoleScoreEntity] = []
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
        self.statusRaw = statusRaw
        self.layoutJSON = layoutJSON
        self.holes = holes
    }
}

@Model
final class HoleScoreEntity {
    var holeNumber: Int
    var par: Int
    var score: Int
    var putts: Int
    var fairwayRaw: String
    var gir: Bool
    var penaltyStrokes: Int
    var sandShots: Int
    var firstPuttDistanceFeet: Int?
    var round: RoundEntity?

    init(
        holeNumber: Int,
        par: Int,
        score: Int,
        putts: Int,
        fairwayRaw: String,
        gir: Bool,
        penaltyStrokes: Int,
        sandShots: Int,
        firstPuttDistanceFeet: Int?
    ) {
        self.holeNumber = holeNumber
        self.par = par
        self.score = score
        self.putts = putts
        self.fairwayRaw = fairwayRaw
        self.gir = gir
        self.penaltyStrokes = penaltyStrokes
        self.sandShots = sandShots
        self.firstPuttDistanceFeet = firstPuttDistanceFeet
    }
}

@Model
final class PracticeSessionEntity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var durationMinutes: Int?
    var locationRaw: String
    var focusRaw: String
    var drillID: String?
    var repsMade: Int?
    var repsAttempted: Int?
    var notes: String

    init(
        id: UUID = UUID(),
        date: Date,
        durationMinutes: Int?,
        locationRaw: String,
        focusRaw: String,
        drillID: String?,
        repsMade: Int?,
        repsAttempted: Int?,
        notes: String
    ) {
        self.id = id
        self.date = date
        self.durationMinutes = durationMinutes
        self.locationRaw = locationRaw
        self.focusRaw = focusRaw
        self.drillID = drillID
        self.repsMade = repsMade
        self.repsAttempted = repsAttempted
        self.notes = notes
    }
}

@Model
final class DrillResultEntity {
    @Attribute(.unique) var id: UUID
    var drillID: String
    var sessionID: UUID
    var date: Date
    var makes: Int
    var attempts: Int
    var hitSuccessMetric: Bool

    init(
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
}

@Model
final class GolferSettingsEntity {
    @Attribute(.unique) var id: String
    var targetBand: Int
    var statsWindow: Int
    var benchmarkOverridesJSON: Data

    init(
        id: String = "default",
        targetBand: Int = 15,
        statsWindow: Int = 10,
        benchmarkOverridesJSON: Data = Data()
    ) {
        self.id = id
        self.targetBand = targetBand
        self.statsWindow = statsWindow
        self.benchmarkOverridesJSON = benchmarkOverridesJSON
    }
}

enum PersistenceController {
    static let schema = Schema([
        CourseEntity.self,
        TeeEntity.self,
        HoleLayoutEntity.self,
        RoundEntity.self,
        HoleScoreEntity.self,
        PracticeSessionEntity.self,
        DrillResultEntity.self,
        GolferSettingsEntity.self,
    ])

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(
            "GolfCoachLocal",
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}

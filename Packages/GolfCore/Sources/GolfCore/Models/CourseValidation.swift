import Foundation

public enum CourseValidationError: Error, Equatable, Sendable {
    case emptyName
    case noTees
    case invalidHoleCount(Int)
    case invalidPar(hole: Int, par: Int)
    case duplicateHoleNumbers
    case invalidSlope(tee: String, slope: Int)
    case invalidRating(tee: String, rating: Double)
    case duplicateTeeNames
    case invalidStrokeIndex(hole: Int, strokeIndex: Int)
}

public enum CourseValidator {
    public static let allowedHoleCounts = [9, 18]
    public static let allowedPars = 3...6
    public static let allowedSlope = 55...155

    public static func validate(_ course: Course) -> [CourseValidationError] {
        var errors: [CourseValidationError] = []

        if course.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.emptyName)
        }
        if course.tees.isEmpty {
            errors.append(.noTees)
        }
        if !allowedHoleCounts.contains(course.holes.count) {
            errors.append(.invalidHoleCount(course.holes.count))
        }

        let numbers = course.holes.map(\.number)
        if Set(numbers).count != numbers.count {
            errors.append(.duplicateHoleNumbers)
        }

        for hole in course.holes {
            if !allowedPars.contains(hole.par) {
                errors.append(.invalidPar(hole: hole.number, par: hole.par))
            }
            if let strokeIndex = hole.strokeIndex {
                let maxIndex = max(course.holes.count, 1)
                if strokeIndex < 1 || strokeIndex > maxIndex {
                    errors.append(.invalidStrokeIndex(hole: hole.number, strokeIndex: strokeIndex))
                }
            }
        }

        let teeNames = course.tees.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        if Set(teeNames).count != teeNames.count {
            errors.append(.duplicateTeeNames)
        }

        for tee in course.tees {
            if !allowedSlope.contains(tee.slope) {
                errors.append(.invalidSlope(tee: tee.name, slope: tee.slope))
            }
            if tee.courseRating <= 0 {
                errors.append(.invalidRating(tee: tee.name, rating: tee.courseRating))
            }
        }

        return errors
    }

    public static func isValid(_ course: Course) -> Bool {
        validate(course).isEmpty
    }
}

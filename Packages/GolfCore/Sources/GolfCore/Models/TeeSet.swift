import Foundation

/// A named set of tees with the ratings used for handicap differentials.
public struct TeeSet: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var name: String
    public var courseRating: Double
    public var slope: Int
    public var yardage: Int?

    public init(
        id: UUID = UUID(),
        name: String,
        courseRating: Double,
        slope: Int,
        yardage: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.courseRating = courseRating
        self.slope = slope
        self.yardage = yardage
    }
}

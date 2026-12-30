import Foundation

/// Layout of a single hole on a course. Stroke index is used for net double bogey.
public struct HoleDefinition: Identifiable, Codable, Hashable, Sendable {
    public var id: Int { number }
    public var number: Int
    public var par: Int
    /// 1 is the hardest hole. Optional so older or incomplete course records still work.
    public var strokeIndex: Int?

    public init(number: Int, par: Int, strokeIndex: Int? = nil) {
        self.number = number
        self.par = par
        self.strokeIndex = strokeIndex
    }

    public var isPar3: Bool { par == 3 }
}

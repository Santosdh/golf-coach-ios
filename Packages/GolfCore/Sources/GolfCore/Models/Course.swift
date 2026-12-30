import Foundation

/// A golf course with one or more tee sets and per-hole pars.
public struct Course: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var name: String
    public var tees: [TeeSet]
    public var holes: [HoleDefinition]

    public init(
        id: UUID = UUID(),
        name: String,
        tees: [TeeSet],
        holes: [HoleDefinition]
    ) {
        self.id = id
        self.name = name
        self.tees = tees
        self.holes = holes.sorted { $0.number < $1.number }
    }

    public var holeCount: Int { holes.count }

    public var par: Int { holes.reduce(0) { $0 + $1.par } }

    public var isEighteenHole: Bool { holes.count == 18 }

    public var isNineHole: Bool { holes.count == 9 }

    public func tee(named name: String) -> TeeSet? {
        tees.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    public func hole(number: Int) -> HoleDefinition? {
        holes.first { $0.number == number }
    }

    /// Stroke index for a hole, falling back to hole number when the course has none.
    public func strokeIndex(forHole number: Int) -> Int {
        if let index = hole(number: number)?.strokeIndex, index > 0 {
            return index
        }
        return number
    }
}

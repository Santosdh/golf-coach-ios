import Foundation

public struct Drill: Identifiable, Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var category: String
    public var target: String
    public var setup: [String]
    public var success: String
    public var difficulty: Int
    public var reps: String

    public init(
        id: String? = nil,
        name: String,
        category: String,
        target: String,
        setup: [String],
        success: String,
        difficulty: Int,
        reps: String
    ) {
        self.id = id ?? Drill.slug(from: name)
        self.name = name
        self.category = category
        self.target = target
        self.setup = setup
        self.success = success
        self.difficulty = difficulty
        self.reps = reps
    }

    public var drillTarget: DrillTarget {
        DrillTarget(rawValue: target)
    }

    public var isFaultDrill: Bool {
        drillTarget.isFault
    }

    public var parsedSuccess: SuccessMetric {
        SuccessMetric.parse(success)
    }

    public static func slug(from name: String) -> String {
        let lowered = name.lowercased()
        let scalars = lowered.unicodeScalars.map { scalar -> Character in
            CharacterSet.alphanumerics.contains(scalar) ? Character(scalar) : "-"
        }
        return String(scalars)
            .split(separator: "-", omittingEmptySubsequences: true)
            .joined(separator: "-")
    }

    enum CodingKeys: String, CodingKey {
        case id, name, category, target, setup, success, difficulty, reps
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        category = try container.decode(String.self, forKey: .category)
        target = try container.decode(String.self, forKey: .target)
        setup = try container.decode([String].self, forKey: .setup)
        success = try container.decode(String.self, forKey: .success)
        difficulty = try container.decode(Int.self, forKey: .difficulty)
        reps = try container.decode(String.self, forKey: .reps)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? Drill.slug(from: name)
    }
}

public struct DrillLibrary: Codable, Hashable, Sendable {
    public var schemaVersion: Int
    public var notes: String
    public var drills: [Drill]

    public init(schemaVersion: Int = 1, notes: String = "", drills: [Drill]) {
        self.schemaVersion = schemaVersion
        self.notes = notes
        self.drills = drills
    }

    public func drill(id: String) -> Drill? {
        drills.first { $0.id == id }
    }

    public func drills(for stat: StatKey) -> [Drill] {
        drills.filter {
            if case .stat(let key) = $0.drillTarget { return key == stat }
            return false
        }
    }

    public var faultDrills: [Drill] {
        drills.filter(\.isFaultDrill)
    }
}

public struct SuccessMetric: Equatable, Sendable {
    public var requiredMakes: Int
    public var requiredAttempts: Int
    public var summary: String

    public init(requiredMakes: Int, requiredAttempts: Int, summary: String) {
        self.requiredMakes = requiredMakes
        self.requiredAttempts = requiredAttempts
        self.summary = summary
    }

    public func isHit(makes: Int, attempts: Int) -> Bool {
        attempts >= requiredAttempts && makes >= requiredMakes
    }

    public static func parse(_ text: String) -> SuccessMetric {
        if let match = text.range(of: #"(\d+)\s*/\s*(\d+)"#, options: .regularExpression) {
            let token = String(text[match])
            let parts = token.split(separator: "/").map { $0.trimmingCharacters(in: .whitespaces) }
            if parts.count == 2, let makes = Int(parts[0]), let attempts = Int(parts[1]), attempts > 0 {
                return SuccessMetric(requiredMakes: makes, requiredAttempts: attempts, summary: text)
            }
        }

        if let match = text.range(of: #"all\s+(\d+)"#, options: [.regularExpression, .caseInsensitive]) {
            let token = String(text[match])
            let digits = token.filter(\.isNumber)
            if let count = Int(digits), count > 0 {
                return SuccessMetric(requiredMakes: count, requiredAttempts: count, summary: text)
            }
        }

        return SuccessMetric(requiredMakes: 1, requiredAttempts: 1, summary: text)
    }
}

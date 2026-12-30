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
    public var why: String
    public var keyFeels: [String]
    public var commonMistakes: [String]
    public var easier: String
    public var harder: String
    public var demoSearch: String
    public var confirmation: [String]
    public var animation: DrillAnimationSpec?

    public init(
        id: String? = nil,
        name: String,
        category: String,
        target: String,
        setup: [String],
        success: String,
        difficulty: Int,
        reps: String,
        why: String = "",
        keyFeels: [String] = [],
        commonMistakes: [String] = [],
        easier: String = "",
        harder: String = "",
        demoSearch: String = "",
        confirmation: [String] = [],
        animation: DrillAnimationSpec? = nil
    ) {
        self.id = id ?? Drill.slug(from: name)
        self.name = name
        self.category = category
        self.target = target
        self.setup = setup
        self.success = success
        self.difficulty = difficulty
        self.reps = reps
        self.why = why
        self.keyFeels = keyFeels
        self.commonMistakes = commonMistakes
        self.easier = easier
        self.harder = harder
        self.demoSearch = demoSearch
        self.confirmation = confirmation
        self.animation = animation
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

    public var demoURL: URL? {
        Drill.youtubeSearchURL(for: demoSearch)
    }

    public var resolvedAnimation: DrillAnimationSpec {
        DrillSceneMapper.spec(for: self)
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

    public static func youtubeSearchURL(for phrase: String) -> URL? {
        let trimmed = phrase.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var components = URLComponents(string: "https://www.youtube.com/results")
        components?.queryItems = [URLQueryItem(name: "search_query", value: trimmed)]
        return components?.url
    }

    enum CodingKeys: String, CodingKey {
        case id, name, category, target, setup, success, difficulty, reps
        case why, keyFeels, commonMistakes, easier, harder, demoSearch
        case confirmation, animation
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
        why = try container.decodeIfPresent(String.self, forKey: .why) ?? ""
        keyFeels = try container.decodeIfPresent([String].self, forKey: .keyFeels) ?? []
        commonMistakes = try container.decodeIfPresent([String].self, forKey: .commonMistakes) ?? []
        easier = try container.decodeIfPresent(String.self, forKey: .easier) ?? ""
        harder = try container.decodeIfPresent(String.self, forKey: .harder) ?? ""
        demoSearch = try container.decodeIfPresent(String.self, forKey: .demoSearch) ?? ""
        confirmation = try container.decodeIfPresent([String].self, forKey: .confirmation) ?? []
        animation = try container.decodeIfPresent(DrillAnimationSpec.self, forKey: .animation)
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
    public var isParseable: Bool

    public init(requiredMakes: Int, requiredAttempts: Int, summary: String, isParseable: Bool = true) {
        self.requiredMakes = requiredMakes
        self.requiredAttempts = requiredAttempts
        self.summary = summary
        self.isParseable = isParseable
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

        return SuccessMetric(requiredMakes: 1, requiredAttempts: 1, summary: text, isParseable: false)
    }
}

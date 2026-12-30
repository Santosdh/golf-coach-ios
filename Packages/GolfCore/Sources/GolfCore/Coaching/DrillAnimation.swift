import Foundation

public enum DrillSceneType: String, Codable, CaseIterable, Sendable, Hashable {
    case lowPoint
    case startLine
    case puttLag
    case landingSpot
    case bunkerEntry
    case tempo
    case swingPath
    case alignment
}

public struct DrillAnimationSpec: Codable, Hashable, Sendable {
    public var scene: DrillSceneType
    public var caption: String
    public var params: [String: String]

    public init(scene: DrillSceneType, caption: String = "", params: [String: String] = [:]) {
        self.scene = scene
        self.caption = caption
        self.params = params
    }

    public var variant: String {
        params["variant"] ?? ""
    }

    enum CodingKeys: String, CodingKey {
        case scene, caption, params
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        scene = try container.decode(DrillSceneType.self, forKey: .scene)
        caption = try container.decodeIfPresent(String.self, forKey: .caption) ?? ""
        params = try container.decodeIfPresent([String: String].self, forKey: .params) ?? [:]
    }
}

public enum DrillSceneMapper {
    /// Uses the seed animation when present, otherwise picks a scene from category and name.
    public static func spec(for drill: Drill) -> DrillAnimationSpec {
        if let animation = drill.animation {
            return animation
        }
        return DrillAnimationSpec(scene: fallbackScene(for: drill), caption: "")
    }

    public static func fallbackScene(for drill: Drill) -> DrillSceneType {
        let name = drill.name.lowercased()
        if name.contains("towel drill") || name.contains("ball-first") { return .lowPoint }
        if name.contains("bunker") { return .bunkerEntry }
        if name.contains("tempo") || name.contains("metronome") { return .tempo }
        if name.contains("alignment") || name.contains("chair") { return .alignment }
        if name.contains("headcover") || name.contains("pump") || name.contains("towel under") { return .swingPath }
        if name.contains("putt") || name.contains("lag") { return .puttLag }
        if name.contains("chip") || name.contains("wedge") || name.contains("bump") || name.contains("up-and-down") {
            return .landingSpot
        }

        switch drill.category.lowercased() {
        case "driver": return .startLine
        case "irons": return .lowPoint
        case "wedges": return .landingSpot
        case "chipping": return .landingSpot
        case "putting": return .puttLag
        case "swing change": return .swingPath
        default: return .alignment
        }
    }
}

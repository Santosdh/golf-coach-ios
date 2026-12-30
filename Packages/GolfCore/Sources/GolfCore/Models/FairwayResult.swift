import Foundation

/// Tee-shot result relative to the fairway. Par 3 holes use ``notApplicable``.
public enum FairwayResult: String, Codable, CaseIterable, Sendable, Hashable {
    case hit
    case left
    case right
    case short
    case notApplicable

    public var isApplicable: Bool {
        self != .notApplicable
    }

    public var isHit: Bool {
        self == .hit
    }

    public var displayName: String {
        switch self {
        case .hit: return "Hit"
        case .left: return "Left"
        case .right: return "Right"
        case .short: return "Short"
        case .notApplicable: return "N/A"
        }
    }
}

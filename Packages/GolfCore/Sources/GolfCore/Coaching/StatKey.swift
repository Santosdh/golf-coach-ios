import Foundation

/// Stat keys used by typical benchmarks, gap ranking, and drill targets.
public enum StatKey: String, Codable, CaseIterable, Sendable, Hashable {
    case scoringAvg
    case fairwaysPct
    case girPct
    case puttsPerRound
    case threePuttRate
    case upAndDownPct
    case sandSavePct
    case penaltiesPerRound
    case puttsPerGIR

    public var displayName: String {
        switch self {
        case .scoringAvg: return "Scoring average"
        case .fairwaysPct: return "Fairways"
        case .girPct: return "GIR"
        case .puttsPerRound: return "Putts / round"
        case .threePuttRate: return "3-putt rate"
        case .upAndDownPct: return "Up and down"
        case .sandSavePct: return "Sand saves"
        case .penaltiesPerRound: return "Penalties / round"
        case .puttsPerGIR: return "Putts / GIR"
        }
    }

    /// Higher values are better for these stats.
    public var higherIsBetter: Bool {
        switch self {
        case .fairwaysPct, .girPct, .upAndDownPct, .sandSavePct:
            return true
        case .scoringAvg, .puttsPerRound, .threePuttRate, .penaltiesPerRound, .puttsPerGIR:
            return false
        }
    }

    public var isPercentage: Bool {
        switch self {
        case .fairwaysPct, .girPct, .threePuttRate, .upAndDownPct, .sandSavePct:
            return true
        default:
            return false
        }
    }

    /// Stats present on the typical benchmark table.
    public static var benchmarkStats: [StatKey] {
        [.scoringAvg, .fairwaysPct, .girPct, .puttsPerRound, .threePuttRate, .upAndDownPct, .sandSavePct, .penaltiesPerRound]
    }
}

public enum DrillTarget: Equatable, Sendable, Hashable {
    case stat(StatKey)
    case fault(String)

    public init(rawValue: String) {
        if rawValue.hasPrefix("fault:") {
            self = .fault(String(rawValue.dropFirst("fault:".count)))
        } else if let stat = StatKey(rawValue: rawValue) {
            self = .stat(stat)
        } else {
            self = .fault(rawValue)
        }
    }

    public var rawValue: String {
        switch self {
        case .stat(let key): return key.rawValue
        case .fault(let name): return "fault:\(name)"
        }
    }

    public var isFault: Bool {
        if case .fault = self { return true }
        return false
    }
}

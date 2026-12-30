import Foundation

public struct TypicalBenchmark: Codable, Hashable, Sendable, Identifiable {
    public var id: Int { band }
    public var band: Int
    public var scoringAvg: Double
    public var fairwaysPct: Double
    public var girPct: Double
    public var puttsPerRound: Double
    public var threePuttRate: Double
    public var upAndDownPct: Double
    public var sandSavePct: Double
    public var penaltiesPerRound: Double

    public init(
        band: Int,
        scoringAvg: Double,
        fairwaysPct: Double,
        girPct: Double,
        puttsPerRound: Double,
        threePuttRate: Double,
        upAndDownPct: Double,
        sandSavePct: Double,
        penaltiesPerRound: Double
    ) {
        self.band = band
        self.scoringAvg = scoringAvg
        self.fairwaysPct = fairwaysPct
        self.girPct = girPct
        self.puttsPerRound = puttsPerRound
        self.threePuttRate = threePuttRate
        self.upAndDownPct = upAndDownPct
        self.sandSavePct = sandSavePct
        self.penaltiesPerRound = penaltiesPerRound
    }

    public var displayName: String {
        band == 0 ? "Scratch" : "\(band)"
    }

    public func value(for stat: StatKey) -> Double? {
        switch stat {
        case .scoringAvg: return scoringAvg
        case .fairwaysPct: return fairwaysPct
        case .girPct: return girPct
        case .puttsPerRound: return puttsPerRound
        case .threePuttRate: return threePuttRate
        case .upAndDownPct: return upAndDownPct
        case .sandSavePct: return sandSavePct
        case .penaltiesPerRound: return penaltiesPerRound
        case .puttsPerGIR: return nil
        }
    }

    public mutating func setValue(_ value: Double, for stat: StatKey) {
        switch stat {
        case .scoringAvg: scoringAvg = value
        case .fairwaysPct: fairwaysPct = value
        case .girPct: girPct = value
        case .puttsPerRound: puttsPerRound = value
        case .threePuttRate: threePuttRate = value
        case .upAndDownPct: upAndDownPct = value
        case .sandSavePct: sandSavePct = value
        case .penaltiesPerRound: penaltiesPerRound = value
        case .puttsPerGIR: break
        }
    }
}

public struct BenchmarkTable: Codable, Hashable, Sendable {
    public var schemaVersion: Int
    public var label: String
    public var notes: String
    public var defaultBand: Int
    public var benchmarks: [TypicalBenchmark]

    public init(
        schemaVersion: Int = 1,
        label: String = "typical",
        notes: String = "",
        defaultBand: Int = 15,
        benchmarks: [TypicalBenchmark]
    ) {
        self.schemaVersion = schemaVersion
        self.label = label
        self.notes = notes
        self.defaultBand = defaultBand
        self.benchmarks = benchmarks.sorted { $0.band < $1.band }
    }

    public func band(_ value: Int) -> TypicalBenchmark? {
        benchmarks.first { $0.band == value }
    }

    /// Next lower handicap band, which is the next better typical level.
    public func nextBetterBand(than band: Int) -> TypicalBenchmark? {
        benchmarks.last { $0.band < band }
    }

    public func applyingOverrides(_ overrides: [TypicalBenchmark]) -> BenchmarkTable {
        var copy = self
        for override in overrides {
            if let index = copy.benchmarks.firstIndex(where: { $0.band == override.band }) {
                copy.benchmarks[index] = override
            }
        }
        return copy
    }
}

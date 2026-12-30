import Foundation

enum StatsMath {
    static func percentage(_ numerator: Int, of denominator: Int) -> Double? {
        guard denominator > 0 else { return nil }
        return (Double(numerator) / Double(denominator)) * 100.0
    }

    static func average(_ total: Int, count: Int) -> Double? {
        guard count > 0 else { return nil }
        return Double(total) / Double(count)
    }

    static func average(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
}

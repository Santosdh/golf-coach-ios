import Foundation

enum WHSRounding {
    /// WHS nearest-tenth rounding: `.5` rounds upward toward +∞.
    /// Minus differentials therefore round toward zero at the midpoint (`-1.55` → `-1.5`).
    static func nearestTenth(_ value: Double) -> Double {
        // Tiny epsilon absorbs binary floating-point error such as 10.15 * 10 = 101.4999...
        floor(value * 10.0 + 0.5 + 1e-10) / 10.0
    }

    /// Nearest whole number, with `.5` rounded upward toward +∞.
    static func nearestWhole(_ value: Double) -> Int {
        Int(floor(value + 0.5 + 1e-10))
    }
}

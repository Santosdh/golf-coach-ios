import SwiftUI

struct DrillScenePalette {
    var skyTop: Color
    var skyBottom: Color
    var hill: Color
    var tree: Color
    var turfLight: Color
    var turfDark: Color
    var turfShadow: Color
    var fringe: Color
    var sand: Color
    var sandGrain: Color
    var ball: Color
    var ballShade: Color
    var ballHighlight: Color
    var dimple: Color
    var shadow: Color
    var shaft: Color
    var grip: Color
    var metal: Color
    var metalDark: Color
    var towel: Color
    var towelFold: Color
    var stick: Color
    var tee: Color
    var flag: Color
    var cup: Color
    var ink: Color
    var inkMuted: Color
    var calloutFill: Color
    var good: Color
    var bad: Color
    var trail: Color
    var shirt: Color
    var pants: Color
    var skin: Color
    var shoe: Color

    static func current(_ scheme: ColorScheme) -> DrillScenePalette {
        scheme == .dark ? .dark : .light
    }

    static let light = DrillScenePalette(
        skyTop: Color(red: 0.62, green: 0.80, blue: 0.93),
        skyBottom: Color(red: 0.86, green: 0.93, blue: 0.96),
        hill: Color(red: 0.42, green: 0.62, blue: 0.40),
        tree: Color(red: 0.22, green: 0.42, blue: 0.28),
        turfLight: Color(red: 0.46, green: 0.70, blue: 0.34),
        turfDark: Color(red: 0.34, green: 0.58, blue: 0.28),
        turfShadow: Color(red: 0.24, green: 0.42, blue: 0.22),
        fringe: Color(red: 0.52, green: 0.72, blue: 0.36),
        sand: Color(red: 0.86, green: 0.76, blue: 0.50),
        sandGrain: Color(red: 0.72, green: 0.60, blue: 0.34),
        ball: Color(red: 0.97, green: 0.97, blue: 0.95),
        ballShade: Color(red: 0.78, green: 0.80, blue: 0.78),
        ballHighlight: Color.white,
        dimple: Color(red: 0.70, green: 0.72, blue: 0.70),
        shadow: Color.black.opacity(0.22),
        shaft: Color(red: 0.55, green: 0.57, blue: 0.60),
        grip: Color(red: 0.18, green: 0.18, blue: 0.20),
        metal: Color(red: 0.72, green: 0.74, blue: 0.76),
        metalDark: Color(red: 0.38, green: 0.40, blue: 0.42),
        towel: Color(red: 0.96, green: 0.95, blue: 0.90),
        towelFold: Color(red: 0.82, green: 0.80, blue: 0.72),
        stick: Color(red: 0.93, green: 0.55, blue: 0.18),
        tee: Color(red: 0.95, green: 0.93, blue: 0.88),
        flag: Color(red: 0.78, green: 0.18, blue: 0.18),
        cup: Color(red: 0.12, green: 0.12, blue: 0.12),
        ink: Color(red: 0.12, green: 0.18, blue: 0.14),
        inkMuted: Color(red: 0.28, green: 0.36, blue: 0.30),
        calloutFill: Color.white.opacity(0.88),
        good: Color(red: 0.13, green: 0.45, blue: 0.27),
        bad: Color(red: 0.72, green: 0.18, blue: 0.18),
        trail: Color(red: 0.13, green: 0.45, blue: 0.27).opacity(0.45),
        shirt: Color(red: 0.16, green: 0.42, blue: 0.30),
        pants: Color(red: 0.22, green: 0.26, blue: 0.30),
        skin: Color(red: 0.86, green: 0.70, blue: 0.56),
        shoe: Color(red: 0.18, green: 0.16, blue: 0.14)
    )

    static let dark = DrillScenePalette(
        skyTop: Color(red: 0.10, green: 0.16, blue: 0.24),
        skyBottom: Color(red: 0.16, green: 0.24, blue: 0.30),
        hill: Color(red: 0.16, green: 0.28, blue: 0.22),
        tree: Color(red: 0.10, green: 0.22, blue: 0.16),
        turfLight: Color(red: 0.22, green: 0.40, blue: 0.24),
        turfDark: Color(red: 0.16, green: 0.32, blue: 0.20),
        turfShadow: Color(red: 0.10, green: 0.20, blue: 0.14),
        fringe: Color(red: 0.26, green: 0.42, blue: 0.24),
        sand: Color(red: 0.52, green: 0.44, blue: 0.28),
        sandGrain: Color(red: 0.40, green: 0.32, blue: 0.18),
        ball: Color(red: 0.92, green: 0.93, blue: 0.90),
        ballShade: Color(red: 0.62, green: 0.64, blue: 0.62),
        ballHighlight: Color.white,
        dimple: Color(red: 0.55, green: 0.57, blue: 0.55),
        shadow: Color.black.opacity(0.40),
        shaft: Color(red: 0.70, green: 0.72, blue: 0.74),
        grip: Color(red: 0.12, green: 0.12, blue: 0.14),
        metal: Color(red: 0.78, green: 0.80, blue: 0.82),
        metalDark: Color(red: 0.42, green: 0.44, blue: 0.46),
        towel: Color(red: 0.86, green: 0.84, blue: 0.76),
        towelFold: Color(red: 0.68, green: 0.66, blue: 0.56),
        stick: Color(red: 0.95, green: 0.62, blue: 0.24),
        tee: Color(red: 0.90, green: 0.88, blue: 0.82),
        flag: Color(red: 0.86, green: 0.28, blue: 0.26),
        cup: Color(red: 0.06, green: 0.06, blue: 0.06),
        ink: Color(red: 0.92, green: 0.94, blue: 0.90),
        inkMuted: Color(red: 0.70, green: 0.76, blue: 0.70),
        calloutFill: Color(red: 0.12, green: 0.16, blue: 0.14).opacity(0.88),
        good: Color(red: 0.38, green: 0.74, blue: 0.48),
        bad: Color(red: 0.92, green: 0.38, blue: 0.34),
        trail: Color(red: 0.38, green: 0.74, blue: 0.48).opacity(0.50),
        shirt: Color(red: 0.28, green: 0.58, blue: 0.40),
        pants: Color(red: 0.28, green: 0.32, blue: 0.36),
        skin: Color(red: 0.82, green: 0.66, blue: 0.52),
        shoe: Color(red: 0.14, green: 0.12, blue: 0.10)
    )
}

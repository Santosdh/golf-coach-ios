import GolfCore
import SwiftUI

enum DrillScenePainter {
    static func draw(
        spec: DrillAnimationSpec,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        switch spec.scene {
        case .lowPoint:
            drawLowPoint(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .startLine:
            drawStartLine(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .puttLag:
            drawPuttLag(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .landingSpot:
            drawLandingSpot(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .bunkerEntry:
            drawBunker(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .tempo:
            drawTempo(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .swingPath:
            drawSwingPath(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        case .alignment:
            drawAlignment(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        }
        DrillSceneArt.verdict(context: &context, size: size, mistake: mistake, palette: palette)
    }

    private static func drawLowPoint(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.70
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)

        let ball = CGPoint(x: size.width * 0.64, y: groundY - 12)
        let towelRect = CGRect(x: size.width * 0.42, y: groundY - 16, width: 64, height: 20)
        let impact = 0.50
        let swing = DrillSceneArt.ease(min(progress / 0.78, 1))
        let lowX = mistake ? towelRect.midX : ball.x + 22

        let golferOrigin = CGPoint(x: size.width * 0.28, y: groundY + 2)
        let pose = DrillGolfer.swingPose(progress: swing, origin: golferOrigin, scale: 1.36, view: .faceOn, mistake: mistake)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, view: .faceOn)

        let clubHead = clubOnArc(progress: swing, lowX: lowX, groundY: groundY, size: size)
        DrillSceneArt.club(kind: .iron, hands: DrillGolfer.hands(pose), head: clubHead, palette: palette, context: &context)
        drawArcGuide(context: &context, lowX: lowX, groundY: groundY, size: size, palette: palette, mistake: mistake)

        DrillSceneArt.towel(context: &context, rect: towelRect, palette: palette, hit: mistake && progress > impact)
        let compression: CGFloat = (!mistake && abs(progress - impact) < 0.045) ? 1 : 0
        if progress < impact || mistake {
            DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 10.5, compression: compression)
        }

        if progress > impact {
            if mistake {
                DrillSceneArt.particles(context: &context, origin: CGPoint(x: towelRect.midX, y: groundY), progress: min((progress - impact) / 0.25, 1), palette: palette, kind: .turf, enabled: !reduceMotion)
                fillDivot(context: &context, at: CGPoint(x: towelRect.midX - 8, y: groundY), palette: palette)
            } else {
                fillDivot(context: &context, at: CGPoint(x: ball.x + 14, y: groundY), palette: palette)
                DrillSceneArt.particles(context: &context, origin: CGPoint(x: ball.x + 10, y: groundY), progress: min((progress - impact) / 0.28, 1), palette: palette, kind: .turf, enabled: !reduceMotion)
                let flightT = DrillSceneArt.easeOut((progress - impact) / 0.50)
                let peak = CGPoint(x: size.width * 0.76, y: groundY - 92)
                let flight = quad(ball, peak, CGPoint(x: size.width * 0.92, y: groundY - 40), flightT)
                DrillSceneArt.trail(context: &context, points: sampleFlight(from: ball, to: flight, peak: peak), palette: palette, mistake: false)
                DrillSceneArt.ball(context: &context, at: flight, palette: palette, radius: 9.5, airborne: true)
            }
        }

        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(text: "Towel 4 in behind", target: CGPoint(x: towelRect.midX, y: towelRect.midY), visible: progress > 0.08),
                SceneCallout(
                    text: mistake ? "Low point behind the ball" : "Low point ahead, divot after",
                    target: CGPoint(x: lowX, y: groundY - 4),
                    visible: progress > 0.42
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawStartLine(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        switch variant {
        case "corridor":
            drawCorridor(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        case "targets":
            drawTargets(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        case "puttGate":
            drawPuttGate(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        default:
            drawGate(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        }
    }

    private static func drawGate(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.78
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)

        var fairway = Path()
        fairway.move(to: CGPoint(x: size.width * 0.18, y: size.height))
        fairway.addLine(to: CGPoint(x: size.width * 0.40, y: groundY - 8))
        fairway.addLine(to: CGPoint(x: size.width * 0.60, y: groundY - 8))
        fairway.addLine(to: CGPoint(x: size.width * 0.82, y: size.height))
        fairway.closeSubpath()
        context.fill(fairway, with: .color(palette.turfLight.opacity(0.55)))

        let flag = CGPoint(x: size.width * 0.50, y: groundY - 18)
        DrillSceneArt.hole(context: &context, at: flag, palette: palette, scale: 1.05)

        let pose = DrillGolfer.swingPose(progress: min(progress * 1.15, 1), origin: CGPoint(x: size.width * 0.42, y: size.height * 0.97), scale: 0.70, view: .downTheLine, mistake: mistake)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .driver, view: .downTheLine)

        let tee = CGPoint(x: size.width * 0.56, y: size.height * 0.90)
        DrillSceneArt.tee(context: &context, at: tee, palette: palette)
        DrillSceneArt.alignmentStick(
            context: &context,
            from: CGPoint(x: size.width * 0.46, y: size.height * 0.64),
            to: CGPoint(x: size.width * 0.46, y: size.height * 0.74),
            palette: palette
        )
        DrillSceneArt.alignmentStick(
            context: &context,
            from: CGPoint(x: size.width * 0.62, y: size.height * 0.64),
            to: CGPoint(x: size.width * 0.62, y: size.height * 0.74),
            palette: palette
        )

        let start = CGPoint(x: tee.x, y: tee.y - 12)
        let t = DrillSceneArt.easeOut(progress)
        let ball: CGPoint
        let ballScale: CGFloat
        if mistake {
            let hit = CGPoint(x: size.width * 0.62, y: size.height * 0.68)
            if progress < 0.48 {
                ball = lerp(start, hit, t / 0.48)
                ballScale = 1 - CGFloat(progress) * 0.28
            } else {
                ball = quad(hit, CGPoint(x: size.width * 0.74, y: size.height * 0.52), CGPoint(x: size.width * 0.78, y: groundY - 8), (progress - 0.48) / 0.52)
                ballScale = 0.70
            }
        } else {
            ball = lerp(start, CGPoint(x: flag.x, y: flag.y - 6), t)
            ballScale = 1 - CGFloat(t) * 0.38
        }
        DrillSceneArt.trail(context: &context, points: [start, ball], palette: palette, mistake: mistake)
        DrillSceneArt.ball(context: &context, at: progress < 0.08 ? start : ball, palette: palette, radius: 10 * ballScale, compression: progress < 0.08 ? 1 : 0, airborne: progress > 0.08)
        if progress < 0.12 {
            DrillSceneArt.particles(context: &context, origin: start, progress: progress / 0.12, palette: palette, kind: .turf, enabled: !reduceMotion)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Open face, hits the right stick" : "Square face through the gate",
                    target: progress < 0.08 ? start : ball,
                    visible: progress > 0.28
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawCorridor(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: 0, overhead: true)
        context.fill(Path(roundedRect: CGRect(x: size.width * 0.34, y: 28, width: size.width * 0.32, height: size.height - 52), cornerRadius: 10), with: .color(palette.turfLight.opacity(0.72)))
        DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width * 0.34, y: 42), palette: palette, scale: 0.8)
        DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width * 0.66, y: 42), palette: palette, scale: 0.8)
        let tee = CGPoint(x: size.width * 0.50, y: size.height * 0.86)
        DrillSceneArt.tee(context: &context, at: tee, palette: palette)
        let count = min(10, Int(progress * 12) + 1)
        for i in 0..<count {
            let endX: CGFloat = mistake
                ? [0.18, 0.82, 0.22, 0.78, 0.50, 0.14, 0.88, 0.30, 0.70, 0.48][i]
                : [0.46, 0.50, 0.54, 0.48, 0.52, 0.47, 0.53, 0.49, 0.51, 0.55][i]
            let end = CGPoint(x: size.width * endX, y: 58 + CGFloat(i % 4) * 10)
            DrillSceneArt.trail(context: &context, points: [tee, CGPoint(x: (tee.x + end.x) / 2 + (mistake ? 0 : 8), y: (tee.y + end.y) / 2), end], palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: end, palette: palette, radius: 6, airborne: true)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Misses spray both edges" : "Most shots finish in the corridor",
                    target: CGPoint(x: size.width * 0.50, y: 64),
                    visible: progress > 0.35
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawTargets(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: 0, overhead: true)
        let flags = [
            CGPoint(x: size.width * 0.28, y: size.height * 0.30),
            CGPoint(x: size.width * 0.50, y: size.height * 0.22),
            CGPoint(x: size.width * 0.72, y: size.height * 0.32),
        ]
        for (index, point) in flags.enumerated() {
            context.stroke(Path(ellipseIn: CGRect(x: point.x - 26, y: point.y - 26, width: 52, height: 52)), with: .color(palette.ink.opacity(0.28)), lineWidth: 1.6)
            DrillSceneArt.hole(context: &context, at: point, palette: palette, scale: 0.85)
            context.draw(Text(["130", "150", "170"][index]).font(.caption2.weight(.semibold)).foregroundColor(palette.ink), at: CGPoint(x: point.x, y: point.y + 32), anchor: .center)
        }
        let tee = CGPoint(x: size.width * 0.50, y: size.height * 0.84)
        DrillSceneArt.tee(context: &context, at: tee, palette: palette)
        let shot = min(2, Int(progress * 3))
        for i in 0...shot {
            let land = mistake ? CGPoint(x: flags[1].x + CGFloat(i) * 6 - 6, y: flags[1].y + 8) : flags[i]
            DrillSceneArt.trail(context: &context, points: [tee, land], palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: land, palette: palette, radius: 8, airborne: true)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Same club, same flag" : "New club and flag each ball",
                    target: flags[mistake ? 1 : shot],
                    visible: progress > 0.2
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawPuttGate(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: 0, overhead: true)
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.24)
        DrillSceneArt.hole(context: &context, at: hole, palette: palette, flag: false, scale: 1.15)
        DrillSceneArt.tee(context: &context, at: CGPoint(x: size.width * 0.36, y: size.height * 0.66), palette: palette)
        DrillSceneArt.tee(context: &context, at: CGPoint(x: size.width * 0.64, y: size.height * 0.66), palette: palette)
        let ballStart = CGPoint(x: size.width * 0.50, y: size.height * 0.56)
        let putterX = mistake ? size.width * 0.50 + CGFloat(progress) * 16 : size.width * 0.50
        let putterY = size.height * (0.78 - CGFloat(DrillSceneArt.ease(progress)) * 0.16)
        DrillSceneArt.club(kind: .putter, hands: CGPoint(x: putterX, y: putterY - 34), head: CGPoint(x: putterX, y: putterY), palette: palette, context: &context)
        let ball = progress < 0.38
            ? ballStart
            : lerp(ballStart, mistake ? CGPoint(x: size.width * 0.74, y: size.height * 0.30) : hole, DrillSceneArt.easeOut((progress - 0.38) / 0.62))
        if progress > 0.38 {
            DrillSceneArt.trail(context: &context, points: [ballStart, ball], palette: palette, mistake: mistake)
        }
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 10, compression: abs(progress - 0.38) < 0.04 ? 1 : 0)
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Face twists open, clips the tee" : "Square face through the gate",
                    target: CGPoint(x: putterX, y: putterY),
                    visible: progress > 0.3
                ),
            ],
            size: size,
            palette: palette
        )
        _ = reduceMotion
    }

    private static func drawPuttLag(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: 0, overhead: true)
        switch variant {
        case "circle":
            drawAroundWorld(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        case "breaker":
            drawBreaker(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        default:
            drawLadder(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        }
        _ = reduceMotion
    }

    private static func drawLadder(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        let hole = CGPoint(x: size.width * 0.70, y: size.height * 0.34)
        context.stroke(Path(ellipseIn: CGRect(x: hole.x - 36, y: hole.y - 36, width: 72, height: 72)), with: .color(palette.ink.opacity(0.42)), lineWidth: 2)
        DrillSceneArt.hole(context: &context, at: hole, palette: palette, flag: false, scale: 1.15)
        let starts = [
            CGPoint(x: size.width * 0.18, y: size.height * 0.78),
            CGPoint(x: size.width * 0.30, y: size.height * 0.68),
            CGPoint(x: size.width * 0.42, y: size.height * 0.58),
        ]
        for (index, start) in starts.enumerated() {
            let finish = mistake
                ? (index.isMultiple(of: 2) ? CGPoint(x: hole.x + 52, y: hole.y + 18) : CGPoint(x: hole.x - 56, y: hole.y + 30))
                : CGPoint(x: hole.x + CGFloat(index - 1) * 10, y: hole.y + 12)
            let ball = lerp(start, finish, DrillSceneArt.easeOut(progress))
            DrillSceneArt.trail(context: &context, points: [start, ball], palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 8)
            context.fill(
                Path(roundedRect: CGRect(x: start.x - 26, y: start.y + 14, width: mistake ? 16 : CGFloat(22 + index * 12), height: 5), cornerRadius: 2),
                with: .color(palette.ink.opacity(0.38))
            )
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Jabby stroke misses the circle" : "Dies inside the 3 ft circle",
                    target: hole,
                    visible: progress > 0.45
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawAroundWorld(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.50)
        context.stroke(Path(ellipseIn: CGRect(x: hole.x - 78, y: hole.y - 78, width: 156, height: 156)), with: .color(palette.ink.opacity(0.18)), lineWidth: 1.4)
        DrillSceneArt.hole(context: &context, at: hole, palette: palette, flag: false, scale: 1.15)
        let made = mistake ? 0 : min(6, Int(progress * 7))
        for i in 0..<6 {
            let angle = Double(i) / 6.0 * .pi * 2 - .pi / 2
            let start = CGPoint(x: hole.x + CGFloat(cos(angle)) * 72, y: hole.y + CGFloat(sin(angle)) * 72)
            if i < made { continue }
            let active = i == min(5, Int(progress * 6))
            DrillSceneArt.ball(context: &context, at: start, palette: palette, radius: active ? 8.5 : 7)
            if active {
                let finish = mistake ? CGPoint(x: hole.x + 18, y: hole.y + 14) : hole
                let ball = lerp(start, finish, DrillSceneArt.easeOut((progress * 6).truncatingRemainder(dividingBy: 1)))
                DrillSceneArt.trail(context: &context, points: [start, ball], palette: palette, mistake: mistake)
                DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 8)
            }
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Weak putt, streak resets" : "Firm pace, next ball lights up",
                    target: hole,
                    visible: progress > 0.2
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawBreaker(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        let hole = CGPoint(x: size.width * 0.62, y: size.height * 0.30)
        let start = CGPoint(x: size.width * 0.28, y: size.height * 0.78)
        let aim = CGPoint(x: size.width * 0.50, y: size.height * 0.32)
        DrillSceneArt.hole(context: &context, at: hole, palette: palette, flag: false, scale: 1.15)
        DrillSceneArt.trail(context: &context, points: [start, aim], palette: palette, mistake: false)
        let ball: CGPoint
        if mistake {
            ball = progress < 0.7
                ? quad(start, CGPoint(x: size.width * 0.40, y: size.height * 0.48), CGPoint(x: hole.x - 24, y: hole.y + 18), DrillSceneArt.easeOut(progress / 0.7))
                : lerp(CGPoint(x: hole.x - 24, y: hole.y + 18), CGPoint(x: hole.x - 8, y: hole.y + 24), (progress - 0.7) / 0.3)
        } else {
            ball = quad(start, aim, hole, DrillSceneArt.easeOut(progress))
        }
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 10)
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Under-read, falls low" : "Follows the curve into the cup",
                    target: hole,
                    visible: progress > 0.4
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawLandingSpot(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        switch variant {
        case "clock":
            drawClock(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        case "nineBalls":
            drawNine(mistake: mistake, progress: progress, context: &context, size: size, palette: palette)
        case "bump":
            drawBump(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        default:
            drawChip(mistake: mistake, progress: progress, context: &context, size: size, palette: palette, reduceMotion: reduceMotion)
        }
    }

    private static func drawChip(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.70
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        context.fill(Path(CGRect(x: 0, y: groundY, width: size.width * 0.34, height: size.height - groundY)), with: .color(palette.fringe))
        let towel = CGRect(x: size.width * 0.50, y: groundY - 12, width: 52, height: 16)
        DrillSceneArt.towel(context: &context, rect: towel, palette: palette, hit: false)
        DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width * 0.84, y: groundY - 4), palette: palette, scale: 0.9)
        let pose = DrillGolfer.swingPose(progress: min(progress * 1.2, 1), origin: CGPoint(x: size.width * 0.16, y: groundY), scale: 1.05, view: .faceOn, mistake: mistake, halfSwing: true)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .wedge, view: .faceOn)
        let start = CGPoint(x: size.width * 0.28, y: groundY - 10)
        let land = mistake ? CGPoint(x: size.width * 0.74, y: groundY - 10) : CGPoint(x: towel.midX, y: groundY - 10)
        let peak = CGPoint(x: (start.x + land.x) / 2, y: groundY - (mistake ? 96 : 62))
        let ball = progress < 0.55
            ? quad(start, peak, land, DrillSceneArt.ease(progress / 0.55))
            : lerp(land, mistake ? CGPoint(x: size.width * 0.96, y: groundY - 10) : CGPoint(x: size.width * 0.84, y: groundY - 10), DrillSceneArt.easeOut((progress - 0.55) / 0.45))
        DrillSceneArt.trail(context: &context, points: sampleFlight(from: start, to: ball, peak: peak), palette: palette, mistake: mistake)
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 9.5, airborne: progress < 0.55)
        if abs(progress - 0.55) < 0.08 {
            DrillSceneArt.particles(context: &context, origin: land, progress: abs(progress - 0.55) / 0.08, palette: palette, kind: .turf, enabled: !reduceMotion)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Flies the towel and rolls past" : "Lands on the towel, then rolls",
                    target: CGPoint(x: towel.midX, y: towel.minY),
                    visible: progress > 0.4
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawBump(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.70
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width * 0.86, y: groundY - 4), palette: palette, scale: 0.9)
        let start = CGPoint(x: size.width * 0.30, y: groundY - 10)
        let pose = DrillGolfer.swingPose(progress: min(progress * 1.1, 1), origin: CGPoint(x: size.width * 0.18, y: groundY), scale: 1.08, view: .faceOn, mistake: mistake, halfSwing: true)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .iron, view: .faceOn)
        let ball: CGPoint
        if mistake {
            ball = progress < 0.6
                ? quad(start, CGPoint(x: size.width * 0.46, y: groundY - 86), CGPoint(x: size.width * 0.62, y: groundY - 10), DrillSceneArt.ease(progress / 0.6))
                : CGPoint(x: size.width * 0.62, y: groundY - 10)
        } else if progress < 0.32 {
            ball = quad(start, CGPoint(x: size.width * 0.38, y: groundY - 28), CGPoint(x: size.width * 0.46, y: groundY - 10), DrillSceneArt.ease(progress / 0.32))
        } else {
            ball = lerp(CGPoint(x: size.width * 0.46, y: groundY - 10), CGPoint(x: size.width * 0.86, y: groundY - 10), DrillSceneArt.easeOut((progress - 0.32) / 0.68))
        }
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 9.5, airborne: mistake ? progress < 0.6 : progress < 0.32)
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Wrists hinge, ball pops up" : "Quiet wrists: hop, then roll",
                    target: start,
                    visible: progress > 0.25
                ),
            ],
            size: size,
            palette: palette
        )
        _ = reduceMotion
    }

    private static func drawClock(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        let groundY = size.height * 0.74
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        let origin = CGPoint(x: size.width * 0.24, y: groundY)
        let rung = min(2, Int(progress * 3))
        let pose = DrillGolfer.swingPose(progress: (progress * 3).truncatingRemainder(dividingBy: 1), origin: origin, scale: 1.12, view: .faceOn, mistake: mistake, halfSwing: !mistake)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .wedge, view: .faceOn)
        context.stroke(Path(ellipseIn: CGRect(x: origin.x - 42, y: origin.y - 148, width: 84, height: 84)), with: .color(palette.ink.opacity(0.22)), lineWidth: 1.6)
        let flags = [0.58, 0.72, 0.88].map { CGPoint(x: size.width * $0, y: groundY - 4) }
        for (index, point) in flags.enumerated() {
            DrillSceneArt.hole(context: &context, at: point, palette: palette, scale: 0.78)
            context.draw(Text(["40", "60", "80"][index]).font(.caption2.weight(.semibold)).foregroundColor(palette.ink), at: CGPoint(x: point.x, y: groundY + 16), anchor: .center)
        }
        let land = mistake ? CGPoint(x: flags[rung].x - 30, y: groundY - 10) : flags[rung]
        let start = CGPoint(x: size.width * 0.40, y: groundY - 10)
        let local = DrillSceneArt.ease((progress * 3).truncatingRemainder(dividingBy: 1))
        let peak = CGPoint(x: (start.x + land.x) / 2, y: groundY - 78)
        let ball = quad(start, peak, land, local)
        DrillSceneArt.trail(context: &context, points: sampleFlight(from: start, to: ball, peak: peak), palette: palette, mistake: mistake)
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 9, airborne: true)
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Long swing, comes up short" : "Clock length matches the flag",
                    target: flags[rung],
                    visible: progress > 0.2
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawNine(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: 0, overhead: true)
        context.fill(Path(ellipseIn: CGRect(x: size.width * 0.12, y: size.height * 0.16, width: size.width * 0.76, height: size.height * 0.70)), with: .color(palette.turfLight))
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.52)
        DrillSceneArt.hole(context: &context, at: hole, palette: palette, flag: false, scale: 1.1)
        let shown = min(9, Int(progress * 10) + 1)
        for i in 0..<shown {
            let angle = Double(i) / 9.0 * .pi * 2 - .pi / 2
            let start = CGPoint(x: hole.x + CGFloat(cos(angle)) * 86, y: hole.y + CGFloat(sin(angle)) * 76)
            let finish = mistake
                ? CGPoint(x: hole.x + CGFloat(cos(angle)) * 30, y: hole.y + CGFloat(sin(angle)) * 28)
                : CGPoint(x: hole.x + CGFloat(cos(angle)) * 12, y: hole.y + CGFloat(sin(angle)) * 12)
            DrillSceneArt.trail(context: &context, points: [start, finish], palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: start, palette: palette, radius: 6)
            context.draw(Text(mistake ? "✕" : "✓").font(.caption2.weight(.bold)).foregroundColor(mistake ? palette.bad : palette.good), at: CGPoint(x: finish.x + 9, y: finish.y - 9), anchor: .center)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Long leave, then a two-putt" : "Chip close, short putt drops",
                    target: hole,
                    visible: progress > 0.3
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawBunker(
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let sandY = size.height * 0.60
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: sandY)
        var bunker = Path()
        bunker.move(to: CGPoint(x: 0, y: sandY + 8))
        bunker.addQuadCurve(to: CGPoint(x: size.width, y: sandY + 4), control: CGPoint(x: size.width * 0.5, y: sandY - 10))
        bunker.addLine(to: CGPoint(x: size.width, y: size.height))
        bunker.addLine(to: CGPoint(x: 0, y: size.height))
        bunker.closeSubpath()
        context.fill(bunker, with: .color(palette.sand))
        DrillSceneArt.sand(context: &context, rect: CGRect(x: 0, y: sandY + 8, width: size.width, height: size.height - sandY - 8), palette: palette)
        context.fill(Path(CGRect(x: size.width * 0.72, y: sandY - 18, width: size.width * 0.28, height: 20)), with: .color(palette.turfLight))
        DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width * 0.86, y: sandY - 8), palette: palette, scale: 0.8)

        let ball = CGPoint(x: size.width * 0.52, y: sandY - 8)
        var line = Path()
        line.move(to: CGPoint(x: ball.x - 42, y: sandY + 2))
        line.addLine(to: CGPoint(x: ball.x + 16, y: sandY + 2))
        context.stroke(line, with: .color(palette.sandGrain), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 10)

        let pose = DrillGolfer.swingPose(progress: min(progress * 1.05, 1), origin: CGPoint(x: size.width * 0.28, y: sandY + 10), scale: 1.12, view: .faceOn, mistake: mistake, halfSwing: true)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, view: .faceOn)
        let entryX = mistake ? ball.x + 2 : ball.x - 28
        let clubHead = progress < 0.55
            ? CGPoint(x: entryX, y: sandY - 8 + CGFloat(progress / 0.55) * 10)
            : pose.clubHead
        DrillSceneArt.club(kind: .wedge, hands: DrillGolfer.hands(pose), head: clubHead, palette: palette, context: &context)

        if progress > 0.50 {
            if mistake {
                let skull = lerp(ball, CGPoint(x: size.width * 0.94, y: sandY - 78), DrillSceneArt.easeOut((progress - 0.5) / 0.5))
                DrillSceneArt.trail(context: &context, points: [ball, skull], palette: palette, mistake: true)
                DrillSceneArt.ball(context: &context, at: skull, palette: palette, radius: 9, airborne: true)
            } else {
                DrillSceneArt.particles(context: &context, origin: CGPoint(x: entryX + 10, y: sandY), progress: min((progress - 0.5) / 0.3, 1), palette: palette, kind: .sand, enabled: !reduceMotion)
                let carried = lerp(ball, CGPoint(x: size.width * 0.84, y: sandY - 30), DrillSceneArt.easeOut((progress - 0.5) / 0.5))
                DrillSceneArt.trail(context: &context, points: sampleFlight(from: ball, to: carried, peak: CGPoint(x: size.width * 0.68, y: sandY - 48)), palette: palette, mistake: false)
                DrillSceneArt.ball(context: &context, at: carried, palette: palette, radius: 9, airborne: true)
            }
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: mistake ? "Hits the ball first or digs deep" : "Enters 2 in behind the line",
                    target: CGPoint(x: entryX, y: sandY),
                    visible: progress > 0.4
                ),
            ],
            size: size,
            palette: palette
        )
    }

    private static func drawTempo(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.72
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        let pose = DrillGolfer.swingPose(progress: progress, origin: CGPoint(x: size.width * 0.42, y: groundY), scale: 1.28, view: .faceOn, mistake: mistake)
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: variant == "balance" ? .driver : .iron, view: .faceOn)
        DrillSceneArt.ball(context: &context, at: CGPoint(x: size.width * 0.56, y: groundY - 11), palette: palette, radius: 9.5)

        if variant != "balance" {
            let beat = min(4, Int(progress * 4) + 1)
            for i in 1...4 {
                let x = size.width * (0.18 + CGFloat(i - 1) * 0.20)
                let r: CGFloat = beat == i ? 11 : 8
                context.fill(Path(ellipseIn: CGRect(x: x - r, y: size.height * 0.88 - r, width: r * 2, height: r * 2)), with: .color(beat == i ? palette.good : palette.inkMuted.opacity(0.38)))
                context.draw(Text("\(i)").font(.caption2.weight(.semibold)).foregroundColor(beat == i ? .white : palette.ink), at: CGPoint(x: x, y: size.height * 0.88), anchor: .center)
            }
        } else if progress > 0.55 {
            let start = CGPoint(x: size.width * 0.56, y: groundY - 11)
            let end = mistake ? CGPoint(x: size.width * 0.90, y: 56) : CGPoint(x: size.width * 0.62, y: 56)
            let ball = lerp(start, end, DrillSceneArt.easeOut((progress - 0.55) / 0.45))
            DrillSceneArt.trail(context: &context, points: [start, ball], palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 9, airborne: true)
        }

        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: variant == "balance"
                        ? (mistake ? "Over-swing, falls off balance" : "Smooth 75%, balanced finish")
                        : (mistake ? "Rushed transition, about 2:1" : "Top on 3, impact on 4"),
                    target: pose.leadHand,
                    visible: progress > 0.35
                ),
            ],
            size: size,
            palette: palette
        )
        _ = reduceMotion
    }

    private static func drawSwingPath(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.72
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        let view: GolferView = variant == "headcover" ? .downTheLine : .faceOn
        let pose = DrillGolfer.swingPose(progress: progress, origin: CGPoint(x: size.width * 0.38, y: groundY), scale: 1.22, view: view, mistake: mistake, halfSwing: variant == "connection")
        DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .iron, view: view)
        let ball = CGPoint(x: size.width * 0.58, y: groundY - 11)
        DrillSceneArt.ball(context: &context, at: ball, palette: palette, radius: 10)

        if variant == "headcover" {
            DrillSceneArt.headcover(context: &context, rect: CGRect(x: ball.x + 18, y: ball.y - 4, width: 26, height: 18), palette: palette, hit: mistake && progress > 0.55)
        }
        if variant == "connection" {
            let towelY = mistake && progress > 0.45 ? pose.chest.y + 30 : pose.chest.y + 2
            DrillSceneArt.towel(context: &context, rect: CGRect(x: pose.chest.x - 20, y: towelY, width: 40, height: 13), palette: palette, hit: mistake && progress > 0.45)
        }
        if progress > 0.62 {
            let end = mistake ? CGPoint(x: size.width * 0.90, y: groundY - 78) : CGPoint(x: size.width * 0.84, y: groundY - 52)
            let peak = CGPoint(x: size.width * 0.72, y: groundY - 88)
            let flight = quad(ball, peak, end, DrillSceneArt.easeOut((progress - 0.62) / 0.38))
            DrillSceneArt.trail(context: &context, points: sampleFlight(from: ball, to: flight, peak: peak), palette: palette, mistake: mistake)
            DrillSceneArt.ball(context: &context, at: flight, palette: palette, radius: 9, airborne: true)
        }
        DrillSceneArt.callouts(
            context: &context,
            items: [
                SceneCallout(
                    text: swingCallout(variant: variant, mistake: mistake),
                    target: pose.leadHand,
                    visible: progress > 0.35
                ),
            ],
            size: size,
            palette: palette
        )
        _ = reduceMotion
    }

    private static func drawAlignment(
        variant: String,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        reduceMotion: Bool
    ) {
        let groundY = size.height * 0.76
        DrillSceneArt.rangeBackground(context: &context, size: size, palette: palette, groundY: groundY)
        if variant == "posture" {
            drawChair(context: &context, size: size, palette: palette, groundY: groundY)
            let pose = DrillGolfer.swingPose(progress: progress, origin: CGPoint(x: size.width * 0.40, y: groundY), scale: 1.22, view: .downTheLine, mistake: mistake)
            DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .iron, view: .downTheLine)
            DrillSceneArt.ball(context: &context, at: CGPoint(x: size.width * 0.26, y: groundY - 11), palette: palette, radius: 9.5)
            DrillSceneArt.callouts(
                context: &context,
                items: [
                    SceneCallout(
                        text: mistake ? "Hips thrust, glutes leave the chair" : "Hips turn, glutes stay on the chair",
                        target: pose.pelvis,
                        visible: progress > 0.4
                    ),
                ],
                size: size,
                palette: palette
            )
        } else {
            DrillSceneArt.alignmentStick(context: &context, from: CGPoint(x: 22, y: size.height * 0.30), to: CGPoint(x: size.width - 22, y: size.height * 0.30), palette: palette)
            DrillSceneArt.alignmentStick(context: &context, from: CGPoint(x: 22, y: groundY - 8), to: CGPoint(x: size.width - 22, y: groundY - 8), palette: palette)
            DrillSceneArt.hole(context: &context, at: CGPoint(x: size.width - 38, y: size.height * 0.30), palette: palette, scale: 0.8)
            DrillSceneArt.ball(context: &context, at: CGPoint(x: size.width * 0.62, y: size.height * 0.30), palette: palette, radius: 9)
            let pose = DrillGolfer.swingPose(progress: progress, origin: CGPoint(x: size.width * 0.42, y: groundY), scale: 1.12, view: .downTheLine, mistake: mistake)
            DrillGolfer.draw(pose: pose, palette: palette, context: &context, club: .iron, view: .downTheLine)
            DrillSceneArt.callouts(
                context: &context,
                items: [
                    SceneCallout(
                        text: mistake ? "Feet right, shoulders open" : "Body lines match the inner rail",
                        target: pose.leadFoot,
                        visible: progress > 0.2
                    ),
                ],
                size: size,
                palette: palette
            )
        }
        _ = reduceMotion
    }

    private static func drawChair(context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette, groundY: CGFloat) {
        context.fill(Path(roundedRect: CGRect(x: size.width * 0.54, y: size.height * 0.50, width: 52, height: 12), cornerRadius: 3), with: .color(palette.metalDark))
        context.fill(Path(roundedRect: CGRect(x: size.width * 0.90, y: size.height * 0.38, width: 10, height: groundY - size.height * 0.38), cornerRadius: 2), with: .color(palette.metalDark))
        context.fill(Path(CGRect(x: size.width * 0.57, y: size.height * 0.62, width: 7, height: groundY - size.height * 0.62)), with: .color(palette.metalDark))
        context.fill(Path(CGRect(x: size.width * 0.86, y: size.height * 0.62, width: 7, height: groundY - size.height * 0.62)), with: .color(palette.metalDark))
    }

    private static func swingCallout(variant: String, mistake: Bool) -> String {
        switch variant {
        case "lag": return mistake ? "Casting: shaft opens early" : "Hinge held to hip height"
        case "connection": return mistake ? "Chicken wing, towel falls" : "Arms and chest turn together"
        default: return mistake ? "Over the top, hits the cover" : "Drops inside, misses the cover"
        }
    }

    private static func clubOnArc(progress: Double, lowX: CGFloat, groundY: CGFloat, size: CGSize) -> CGPoint {
        let radius = min(size.height * 0.34, size.width * 0.38)
        let start = 3.35
        let end = -0.28
        let angle = start + (end - start) * min(max(progress, 0), 1)
        let point = CGPoint(
            x: lowX + CGFloat(cos(angle)) * radius,
            y: (groundY - radius - 2) + CGFloat(sin(angle)) * radius
        )
        return CGPoint(
            x: min(max(point.x, 28), size.width - 28),
            y: min(max(point.y, 36), groundY - 2)
        )
    }

    private static func drawArcGuide(context: inout GraphicsContext, lowX: CGFloat, groundY: CGFloat, size: CGSize, palette: DrillScenePalette, mistake: Bool) {
        var points: [CGPoint] = []
        for i in 0..<18 {
            points.append(clubOnArc(progress: Double(i) / 17.0, lowX: lowX, groundY: groundY, size: size))
        }
        DrillSceneArt.trail(context: &context, points: points, palette: palette, mistake: mistake)
    }

    private static func fillDivot(context: inout GraphicsContext, at point: CGPoint, palette: DrillScenePalette) {
        context.fill(Path(ellipseIn: CGRect(x: point.x, y: point.y - 4, width: 34, height: 9)), with: .color(palette.turfShadow))
        context.fill(Path(ellipseIn: CGRect(x: point.x + 4, y: point.y - 2, width: 22, height: 5)), with: .color(palette.sand.opacity(0.55)))
    }

    private static func sampleFlight(from start: CGPoint, to end: CGPoint, peak: CGPoint) -> [CGPoint] {
        (0...10).map { i in quad(start, peak, end, Double(i) / 10.0) }
    }

    private static func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
        let u = CGFloat(min(max(t, 0), 1))
        return CGPoint(x: a.x + (b.x - a.x) * u, y: a.y + (b.y - a.y) * u)
    }

    private static func quad(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ t: Double) -> CGPoint {
        let u = 1 - min(max(t, 0), 1)
        let tt = 1 - u
        return CGPoint(
            x: CGFloat(u * u) * a.x + CGFloat(2 * u * tt) * b.x + CGFloat(tt * tt) * c.x,
            y: CGFloat(u * u) * a.y + CGFloat(2 * u * tt) * b.y + CGFloat(tt * tt) * c.y
        )
    }
}

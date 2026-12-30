import GolfCore
import SwiftUI

struct DrillAnimationCard: View {
    let spec: DrillAnimationSpec
    @State private var showMistake = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Form", selection: $showMistake) {
                Text("Correct").tag(false)
                Text("Common mistake").tag(true)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("drill.animation.mode")

            DrillSceneView(spec: spec, mistake: showMistake, reduceMotion: reduceMotion)
                .frame(height: 228)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityIdentifier(showMistake ? "drill.animation.mistake" : "drill.animation.correct")

            if !spec.caption.isEmpty {
                Text(spec.caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct DrillSceneView: View {
    let spec: DrillAnimationSpec
    let mistake: Bool
    let reduceMotion: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 60 : 1.0 / 30.0, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let t = reduceMotion ? 0.72 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3.6) / 3.6
                DrillScenePainter.draw(
                    spec: spec,
                    mistake: mistake,
                    progress: t,
                    context: &context,
                    size: size
                )
            }
        }
    }
}

enum DrillScenePainter {
    static func draw(
        spec: DrillAnimationSpec,
        mistake: Bool,
        progress: Double,
        context: inout GraphicsContext,
        size: CGSize
    ) {
        switch spec.scene {
        case .lowPoint:
            drawLowPoint(mistake: mistake, progress: progress, context: &context, size: size)
        case .startLine:
            drawStartLine(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        case .puttLag:
            drawPuttLag(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        case .landingSpot:
            drawLandingSpot(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        case .bunkerEntry:
            drawBunker(mistake: mistake, progress: progress, context: &context, size: size)
        case .tempo:
            drawTempo(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        case .swingPath:
            drawSwingPath(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        case .alignment:
            drawAlignment(variant: spec.variant, mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    // MARK: - lowPoint

    private static func drawLowPoint(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.70
        ground(context: &context, size: size, y: groundY)

        let ball = CGPoint(x: size.width * 0.50, y: groundY - 8)
        let towel = CGRect(x: size.width * 0.26, y: groundY - 8, width: 42, height: 12)
        fillRect(context: &context, rect: towel, color: mistake && progress > 0.45 ? .red.opacity(0.9) : .white)
        strokeRect(context: &context, rect: towel, color: .gray.opacity(0.5), width: 1)
        fillCircle(context: &context, center: ball, radius: 7, color: .white)
        strokeCircle(context: &context, center: ball, radius: 7, color: .black.opacity(0.25))

        let lowX = mistake ? towel.midX : ball.x + 28
        drawDottedArc(
            context: &context,
            from: CGPoint(x: size.width * 0.16, y: groundY - 78),
            low: CGPoint(x: lowX, y: groundY - 2),
            to: CGPoint(x: size.width * 0.86, y: groundY - 70),
            color: mistake ? .red.opacity(0.7) : GolfTheme.fairway.opacity(0.8)
        )

        let swing = (progress * 2).truncatingRemainder(dividingBy: 1)
        let clubX = size.width * 0.18 + (size.width * 0.66) * CGFloat(swing)
        let clubY = arcY(x: clubX, lowX: lowX, groundY: groundY, size: size)
        strokeLine(context: &context, from: CGPoint(x: clubX - 8, y: clubY - 42), to: CGPoint(x: clubX, y: clubY), color: .primary, width: 3)
        fillRounded(context: &context, rect: CGRect(x: clubX - 10, y: clubY - 4, width: 20, height: 8), color: GolfTheme.fairway)

        if progress > 0.48 {
            if mistake {
                fillRect(context: &context, rect: CGRect(x: towel.minX + 4, y: groundY - 3, width: 26, height: 6), color: Color(red: 0.55, green: 0.38, blue: 0.18))
            } else {
                fillRect(context: &context, rect: CGRect(x: ball.x + 10, y: groundY - 3, width: 30, height: 6), color: Color(red: 0.55, green: 0.38, blue: 0.18))
                let flight = lerp(ball, CGPoint(x: size.width * 0.88, y: groundY - 54), (progress - 0.48) / 0.52)
                fillCircle(context: &context, center: flight, radius: 5, color: .white)
            }
        }

        label(context: &context, text: mistake ? "Low point behind the ball — fat" : "Low point ahead, divot after the ball", at: CGPoint(x: 12, y: 14))
        caption(context: &context, text: "Towel 4 in behind", at: CGPoint(x: towel.minX - 4, y: groundY - 24))
    }

    // MARK: - startLine

    private static func drawStartLine(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        switch variant {
        case "corridor":
            drawCorridor(mistake: mistake, progress: progress, context: &context, size: size)
        case "targets":
            drawRandomTargets(mistake: mistake, progress: progress, context: &context, size: size)
        case "puttGate":
            drawPuttGate(mistake: mistake, progress: progress, context: &context, size: size)
        default:
            drawGateStartLine(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawGateStartLine(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.76, green: 0.87, blue: 0.68))
        let tee = CGPoint(x: size.width * 0.50, y: size.height * 0.82)
        fillRect(context: &context, rect: CGRect(x: tee.x - 2, y: tee.y - 10, width: 4, height: 12), color: .white)
        fillCircle(context: &context, center: CGPoint(x: tee.x, y: tee.y - 14), radius: 6, color: .white)

        let gateY = size.height * 0.46
        fillRect(context: &context, rect: CGRect(x: size.width * 0.38, y: gateY, width: 5, height: 34), color: .orange)
        fillRect(context: &context, rect: CGRect(x: size.width * 0.60, y: gateY, width: 5, height: 34), color: .orange)
        flag(context: &context, at: CGPoint(x: size.width * 0.50, y: size.height * 0.16))

        let start = CGPoint(x: tee.x, y: tee.y - 14)
        if mistake {
            let hit = CGPoint(x: size.width * 0.62, y: gateY + 16)
            let slice = CGPoint(x: size.width * 0.86, y: size.height * 0.22)
            let ball = progress < 0.45
                ? lerp(start, hit, progress / 0.45)
                : quad(hit, CGPoint(x: size.width * 0.78, y: gateY - 10), slice, (progress - 0.45) / 0.55)
            strokeLine(context: &context, from: start, to: ball, color: .red, width: 2)
            fillCircle(context: &context, center: ball, radius: 6, color: .white)
            faceMark(context: &context, at: CGPoint(x: size.width * 0.22, y: size.height * 0.62), open: true)
        } else {
            let through = CGPoint(x: size.width * 0.50, y: size.height * 0.20)
            let ball = lerp(start, through, progress)
            strokeLine(context: &context, from: start, to: ball, color: GolfTheme.fairway, width: 2)
            fillCircle(context: &context, center: ball, radius: 6, color: .white)
            faceMark(context: &context, at: CGPoint(x: size.width * 0.22, y: size.height * 0.62), open: false)
        }
        label(context: &context, text: mistake ? "Open face: starts right, hits the stick" : "Square face: through the gate", at: CGPoint(x: 12, y: 14))
    }

    private static func drawCorridor(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.70, green: 0.84, blue: 0.62))
        fillRect(context: &context, rect: CGRect(x: size.width * 0.34, y: 18, width: size.width * 0.32, height: size.height - 36), color: Color(red: 0.55, green: 0.76, blue: 0.42))
        flag(context: &context, at: CGPoint(x: size.width * 0.34, y: 28))
        flag(context: &context, at: CGPoint(x: size.width * 0.66, y: 28))
        fillRect(context: &context, rect: CGRect(x: size.width * 0.42, y: size.height * 0.82, width: size.width * 0.16, height: 16), color: Color(red: 0.45, green: 0.62, blue: 0.32))

        let tee = CGPoint(x: size.width * 0.50, y: size.height * 0.84)
        let count = min(10, Int(progress * 12) + 1)
        for i in 0..<count {
            let end: CGPoint
            if mistake {
                let spray: [CGFloat] = [0.18, 0.82, 0.22, 0.78, 0.50, 0.14, 0.88, 0.30, 0.70, 0.48]
                end = CGPoint(x: size.width * spray[i], y: 36 + CGFloat(i % 3) * 10)
            } else {
                let inside: [CGFloat] = [0.46, 0.50, 0.54, 0.48, 0.52, 0.47, 0.53, 0.49, 0.51, 0.55]
                end = CGPoint(x: size.width * inside[i], y: 40 + CGFloat(i % 4) * 8)
            }
            let curve = CGPoint(x: (tee.x + end.x) / 2 + (mistake ? 0 : 10), y: (tee.y + end.y) / 2)
            strokeQuad(context: &context, from: tee, control: curve, to: end, color: mistake ? .red.opacity(0.75) : GolfTheme.fairway.opacity(0.85), width: 1.6)
            fillCircle(context: &context, center: end, radius: 3.5, color: .white)
        }
        label(context: &context, text: mistake ? "Lines spray both edges" : "Most shots finish in the corridor", at: CGPoint(x: 12, y: 14))
    }

    private static func drawRandomTargets(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.72, green: 0.85, blue: 0.64))
        fillRect(context: &context, rect: CGRect(x: 16, y: size.height * 0.78, width: size.width - 32, height: 28), color: Color(red: 0.42, green: 0.58, blue: 0.30))
        let flags = [
            CGPoint(x: size.width * 0.28, y: size.height * 0.28),
            CGPoint(x: size.width * 0.50, y: size.height * 0.20),
            CGPoint(x: size.width * 0.72, y: size.height * 0.30),
        ]
        let labels = ["130", "150", "170"]
        for (index, point) in flags.enumerated() {
            strokeCircle(context: &context, center: point, radius: 22, color: .white)
            flag(context: &context, at: point)
            caption(context: &context, text: labels[index], at: CGPoint(x: point.x - 10, y: point.y + 24))
        }

        let tee = CGPoint(x: size.width * 0.50, y: size.height * 0.80)
        let shot = min(2, Int(progress * 3))
        for i in 0...shot {
            let target = mistake ? flags[1] : flags[i]
            let land = mistake
                ? CGPoint(x: target.x + CGFloat(i) * 6 - 6, y: target.y + 8)
                : target
            strokeLine(context: &context, from: tee, to: land, color: mistake ? .red : GolfTheme.fairway, width: 2)
            fillCircle(context: &context, center: land, radius: 5, color: .white)
        }
        label(context: &context, text: mistake ? "Same club, same flag, every ball" : "New club and flag each ball", at: CGPoint(x: 12, y: 14))
    }

    private static func drawPuttGate(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.55, green: 0.76, blue: 0.42))
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.22)
        fillCircle(context: &context, center: hole, radius: 8, color: .black)
        let ballStart = CGPoint(x: size.width * 0.50, y: size.height * 0.58)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.38, y: size.height * 0.70), radius: 4, color: .white)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.62, y: size.height * 0.70), radius: 4, color: .white)

        let putterY = size.height * (0.78 - CGFloat(progress) * 0.16)
        let putterX = mistake ? size.width * 0.50 + CGFloat(progress) * 16 : size.width * 0.50
        let faceTilt: CGFloat = mistake ? 10 : 0
        fillRounded(
            context: &context,
            rect: CGRect(x: putterX - 16, y: putterY, width: 32, height: 10),
            color: mistake ? .red.opacity(0.85) : .gray
        )
        strokeLine(
            context: &context,
            from: CGPoint(x: putterX, y: putterY),
            to: CGPoint(x: putterX + faceTilt, y: putterY - 28),
            color: .primary,
            width: 3
        )

        if progress > 0.35 {
            let finish = mistake ? CGPoint(x: size.width * 0.72, y: size.height * 0.28) : hole
            let ball = lerp(ballStart, finish, (progress - 0.35) / 0.65)
            fillCircle(context: &context, center: ball, radius: 6, color: .white)
        } else {
            fillCircle(context: &context, center: ballStart, radius: 6, color: .white)
        }
        label(context: &context, text: mistake ? "Face twists open, clips the tee" : "Square face through the gate", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - puttLag

    private static func drawPuttLag(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        switch variant {
        case "circle":
            drawAroundTheWorld(mistake: mistake, progress: progress, context: &context, size: size)
        case "breaker":
            drawBreakingPutt(mistake: mistake, progress: progress, context: &context, size: size)
        default:
            drawLagLadder(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawLagLadder(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.55, green: 0.76, blue: 0.42))
        let hole = CGPoint(x: size.width * 0.74, y: size.height * 0.36)
        strokeCircle(context: &context, center: hole, radius: 26, color: .white)
        fillCircle(context: &context, center: hole, radius: 7, color: .black)

        let starts = [
            CGPoint(x: size.width * 0.16, y: size.height * 0.78),
            CGPoint(x: size.width * 0.28, y: size.height * 0.70),
            CGPoint(x: size.width * 0.40, y: size.height * 0.62),
        ]
        let lengths: [CGFloat] = [18, 28, 40]
        for (index, start) in starts.enumerated() {
            fillRect(
                context: &context,
                rect: CGRect(x: start.x - 22, y: start.y + 10, width: mistake ? 14 : lengths[index], height: 5),
                color: .white.opacity(0.85)
            )
            let finish: CGPoint
            if mistake {
                finish = index.isMultiple(of: 2)
                    ? CGPoint(x: hole.x + 46, y: hole.y + 16)
                    : CGPoint(x: hole.x - 50, y: hole.y + 28)
            } else {
                finish = CGPoint(x: hole.x + CGFloat(index - 1) * 8, y: hole.y + 10)
            }
            let ball = lerp(start, finish, progress)
            strokeLine(context: &context, from: start, to: ball, color: mistake ? .red.opacity(0.7) : GolfTheme.fairway, width: 1.5)
            fillCircle(context: &context, center: ball, radius: 5, color: .white)
        }
        label(context: &context, text: mistake ? "Jabby stroke: past or well short" : "Longer stroke, dies in the 3 ft circle", at: CGPoint(x: 12, y: 14))
    }

    private static func drawAroundTheWorld(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.55, green: 0.76, blue: 0.42))
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.50)
        fillCircle(context: &context, center: hole, radius: 8, color: .black)
        let made = mistake ? 0 : min(6, Int(progress * 7))
        for i in 0..<6 {
            let angle = Double(i) / 6.0 * .pi * 2 - .pi / 2
            let start = CGPoint(x: hole.x + CGFloat(cos(angle)) * 58, y: hole.y + CGFloat(sin(angle)) * 58)
            let active = i == min(5, Int(progress * 6))
            if i < made {
                continue
            }
            fillCircle(context: &context, center: start, radius: active ? 7 : 5, color: active ? .yellow : .white)
            if active {
                let finish = mistake
                    ? CGPoint(x: hole.x + 16, y: hole.y + 10)
                    : hole
                let ball = lerp(start, finish, (progress * 6).truncatingRemainder(dividingBy: 1))
                fillCircle(context: &context, center: ball, radius: 5, color: .white)
            }
        }
        caption(context: &context, text: mistake ? "Streak: 0" : "Streak: \(made)", at: CGPoint(x: size.width * 0.42, y: size.height * 0.86))
        label(context: &context, text: mistake ? "Weak putt falls off the low side" : "Firm pace, next ball lights up", at: CGPoint(x: 12, y: 14))
    }

    private static func drawBreakingPutt(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.55, green: 0.76, blue: 0.42))
        let hole = CGPoint(x: size.width * 0.62, y: size.height * 0.28)
        fillCircle(context: &context, center: hole, radius: 8, color: .black)
        let start = CGPoint(x: size.width * 0.28, y: size.height * 0.78)
        let aim = CGPoint(x: size.width * 0.50, y: size.height * 0.30)
        fillCircle(context: &context, center: start, radius: 6, color: .white)
        strokeLine(context: &context, from: start, to: aim, color: .white.opacity(0.8), width: 1.5)
        caption(context: &context, text: "high side", at: CGPoint(x: aim.x - 18, y: aim.y - 18))

        let ball: CGPoint
        if mistake {
            let low = CGPoint(x: hole.x - 22, y: hole.y + 16)
            ball = progress < 0.7
                ? quad(start, CGPoint(x: size.width * 0.40, y: size.height * 0.48), low, progress / 0.7)
                : lerp(low, CGPoint(x: hole.x - 8, y: hole.y + 22), (progress - 0.7) / 0.3)
        } else {
            ball = quad(start, aim, hole, progress)
        }
        fillCircle(context: &context, center: ball, radius: 6, color: .white)
        label(context: &context, text: mistake ? "Under-read: falls low of the cup" : "Follows the curve into the cup", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - landingSpot

    private static func drawLandingSpot(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        switch variant {
        case "clock":
            drawWedgeClock(mistake: mistake, progress: progress, context: &context, size: size)
        case "nineBalls":
            drawUpAndDown(mistake: mistake, progress: progress, context: &context, size: size)
        case "bump":
            drawBumpAndRun(mistake: mistake, progress: progress, context: &context, size: size)
        default:
            drawChipLanding(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawChipLanding(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.70
        fillRect(context: &context, rect: CGRect(x: 0, y: groundY, width: size.width * 0.34, height: size.height - groundY), color: Color(red: 0.50, green: 0.68, blue: 0.32))
        fillRect(context: &context, rect: CGRect(x: size.width * 0.34, y: groundY, width: size.width * 0.66, height: size.height - groundY), color: Color(red: 0.42, green: 0.66, blue: 0.30))
        let towel = CGRect(x: size.width * 0.48, y: groundY - 8, width: 36, height: 10)
        fillRect(context: &context, rect: towel, color: .white)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.82, y: groundY - 6), radius: 6, color: .black)
        flag(context: &context, at: CGPoint(x: size.width * 0.82, y: groundY - 8))

        let start = CGPoint(x: size.width * 0.16, y: groundY - 8)
        fillCircle(context: &context, center: start, radius: 6, color: .white)
        let land = mistake ? CGPoint(x: size.width * 0.72, y: groundY - 8) : CGPoint(x: towel.midX, y: groundY - 8)
        let peak = CGPoint(x: (start.x + land.x) / 2, y: groundY - (mistake ? 86 : 62))
        let ball = progress < 0.55
            ? quad(start, peak, land, progress / 0.55)
            : lerp(land, mistake ? CGPoint(x: size.width * 0.94, y: groundY - 8) : CGPoint(x: size.width * 0.82, y: groundY - 8), (progress - 0.55) / 0.45)
        fillCircle(context: &context, center: ball, radius: 6, color: .white)
        label(context: &context, text: mistake ? "Flies the towel and rolls past" : "Lands on the towel, then rolls", at: CGPoint(x: 12, y: 14))
    }

    private static func drawBumpAndRun(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.70
        ground(context: &context, size: size, y: groundY)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.84, y: groundY - 6), radius: 6, color: .black)
        flag(context: &context, at: CGPoint(x: size.width * 0.84, y: groundY - 8))

        let start = CGPoint(x: size.width * 0.18, y: groundY - 8)
        let hopEnd = CGPoint(x: size.width * 0.38, y: groundY - 8)
        let ball: CGPoint
        if mistake {
            let peak = CGPoint(x: size.width * 0.40, y: groundY - 78)
            let land = CGPoint(x: size.width * 0.58, y: groundY - 8)
            ball = progress < 0.6 ? quad(start, peak, land, progress / 0.6) : land
        } else if progress < 0.32 {
            ball = quad(start, CGPoint(x: size.width * 0.28, y: groundY - 28), hopEnd, progress / 0.32)
        } else {
            ball = lerp(hopEnd, CGPoint(x: size.width * 0.84, y: groundY - 8), (progress - 0.32) / 0.68)
        }
        fillCircle(context: &context, center: ball, radius: 6, color: .white)

        let hinge: CGFloat = mistake ? 18 : 0
        strokeLine(context: &context, from: CGPoint(x: start.x - 6, y: groundY - 48), to: CGPoint(x: start.x + hinge, y: groundY - 10), color: .primary, width: 3)
        label(context: &context, text: mistake ? "Wrists hinge: ball pops up and stops" : "Quiet wrists: hop, then two-thirds roll", at: CGPoint(x: 12, y: 14))
    }

    private static func drawWedgeClock(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.74
        ground(context: &context, size: size, y: groundY)
        let clock = CGPoint(x: size.width * 0.28, y: size.height * 0.40)
        strokeCircle(context: &context, center: clock, radius: 34, color: .white)
        caption(context: &context, text: "12", at: CGPoint(x: clock.x - 6, y: clock.y - 48))

        let rung = min(2, Int(progress * 3))
        let hours: [CGFloat] = mistake ? [0.95, 0.95, 0.95] : [0.62, 0.50, 0.38]
        let flags = [
            CGPoint(x: size.width * 0.58, y: groundY - 8),
            CGPoint(x: size.width * 0.72, y: groundY - 8),
            CGPoint(x: size.width * 0.88, y: groundY - 8),
        ]
        for (index, point) in flags.enumerated() {
            flag(context: &context, at: point)
            caption(context: &context, text: ["40", "60", "80"][index], at: CGPoint(x: point.x - 8, y: groundY + 8))
        }

        let armAngle = hours[rung]
        let hand = CGPoint(x: clock.x + cos(armAngle * .pi) * 30, y: clock.y + sin(armAngle * .pi) * 30)
        strokeLine(context: &context, from: clock, to: hand, color: GolfTheme.fairway, width: 3)
        fillCircle(context: &context, center: CGPoint(x: clock.x, y: clock.y + 28), radius: 10, color: GolfTheme.fairway.opacity(0.4))

        let land = mistake ? CGPoint(x: flags[rung].x - 28, y: groundY - 8) : flags[rung]
        let start = CGPoint(x: size.width * 0.40, y: groundY - 8)
        let local = (progress * 3).truncatingRemainder(dividingBy: 1)
        let ball = quad(start, CGPoint(x: (start.x + land.x) / 2, y: groundY - 70), land, local)
        fillCircle(context: &context, center: ball, radius: 5, color: .white)
        label(context: &context, text: mistake ? "Long swing, decelerates, comes up short" : "Clock length matches the yardage flag", at: CGPoint(x: 12, y: 14))
    }

    private static func drawUpAndDown(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.62, green: 0.80, blue: 0.48))
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.50, y: size.height * 0.52), radius: min(size.width, size.height) * 0.36, color: Color(red: 0.48, green: 0.72, blue: 0.36))
        let hole = CGPoint(x: size.width * 0.50, y: size.height * 0.50)
        fillCircle(context: &context, center: hole, radius: 6, color: .black)

        let shown = min(9, Int(progress * 10) + 1)
        for i in 0..<shown {
            let angle = Double(i) / 9.0 * .pi * 2 - .pi / 2
            let start = CGPoint(x: hole.x + CGFloat(cos(angle)) * 78, y: hole.y + CGFloat(sin(angle)) * 70)
            caption(context: &context, text: "\(i + 1)", at: CGPoint(x: start.x - 4, y: start.y - 16))
            let finish = mistake
                ? CGPoint(x: hole.x + CGFloat(cos(angle)) * 28, y: hole.y + CGFloat(sin(angle)) * 26)
                : CGPoint(x: hole.x + CGFloat(cos(angle)) * 10, y: hole.y + CGFloat(sin(angle)) * 10)
            strokeLine(context: &context, from: start, to: finish, color: mistake ? .red : GolfTheme.fairway, width: 1.5)
            fillCircle(context: &context, center: start, radius: 4, color: .white)
            mark(context: &context, at: CGPoint(x: finish.x + 8, y: finish.y - 8), ok: !mistake)
        }
        label(context: &context, text: mistake ? "Long leave, then a two-putt" : "Chip close, short putt drops", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - bunker

    private static func drawBunker(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let sandY = size.height * 0.62
        fillRect(context: &context, rect: CGRect(x: 0, y: sandY, width: size.width, height: size.height - sandY), color: Color(red: 0.86, green: 0.76, blue: 0.48))
        fillRect(context: &context, rect: CGRect(x: size.width * 0.70, y: sandY - 18, width: size.width * 0.30, height: 18), color: Color(red: 0.42, green: 0.66, blue: 0.30))
        let ball = CGPoint(x: size.width * 0.48, y: sandY - 6)
        fillCircle(context: &context, center: ball, radius: 7, color: .white)
        strokeLine(context: &context, from: CGPoint(x: ball.x - 36, y: sandY), to: CGPoint(x: ball.x + 10, y: sandY), color: .brown, width: 2)

        let entryX = mistake ? ball.x + 2 : ball.x - 24
        let club = CGPoint(x: entryX, y: sandY - 8 + CGFloat(min(progress, 0.55)) * 18)
        strokeLine(context: &context, from: CGPoint(x: club.x - 16, y: club.y - 44), to: club, color: .primary, width: 3)
        fillRounded(context: &context, rect: CGRect(x: club.x - 14, y: club.y - 4, width: 22, height: 8), color: .gray)

        if progress > 0.5 {
            if mistake {
                let skull = lerp(ball, CGPoint(x: size.width * 0.92, y: sandY - 70), (progress - 0.5) / 0.5)
                fillCircle(context: &context, center: skull, radius: 6, color: .white)
            } else {
                fillCircle(context: &context, center: CGPoint(x: ball.x + 18, y: sandY - 28), radius: 12, color: .white.opacity(0.55))
                let carried = lerp(ball, CGPoint(x: size.width * 0.82, y: sandY - 28), (progress - 0.5) / 0.5)
                fillCircle(context: &context, center: carried, radius: 6, color: .white)
            }
        }
        label(context: &context, text: mistake ? "Hits the ball first or digs too deep" : "Enters 2 in behind, sand carries the ball", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - tempo

    private static func drawTempo(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        if variant == "balance" {
            drawBalanceTempo(mistake: mistake, progress: progress, context: &context, size: size)
        } else {
            drawMetronome(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawMetronome(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let beat = min(4, Int(progress * 4) + 1)
        for i in 1...4 {
            let x = size.width * (0.18 + CGFloat(i - 1) * 0.20)
            fillCircle(context: &context, center: CGPoint(x: x, y: size.height * 0.82), radius: beat == i ? 11 : 7, color: beat == i ? GolfTheme.fairway : .gray.opacity(0.6))
            caption(context: &context, text: "\(i)", at: CGPoint(x: x - 3, y: size.height * 0.88))
        }

        let topBeat = mistake ? 0.38 : 0.72
        let clubY: CGFloat
        if progress < topBeat {
            clubY = size.height * (0.58 - CGFloat(progress / topBeat) * 0.30)
        } else {
            clubY = size.height * (0.28 + CGFloat((progress - topBeat) / (1 - topBeat)) * 0.28)
        }
        let clubX = size.width * 0.52
        fillCircle(context: &context, center: CGPoint(x: clubX, y: size.height * 0.46), radius: 12, color: GolfTheme.fairway.opacity(0.35))
        strokeLine(context: &context, from: CGPoint(x: clubX, y: clubY), to: CGPoint(x: clubX + 16, y: clubY + 36), color: .primary, width: 3)
        caption(context: &context, text: mistake ? "Ratio ~2:1" : "Ratio 3:1", at: CGPoint(x: size.width * 0.40, y: 36))
        label(context: &context, text: mistake ? "Rushed takeaway and early transition" : "Top on beat 3, impact on beat 4", at: CGPoint(x: 12, y: 14))
    }

    private static func drawBalanceTempo(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.76, green: 0.87, blue: 0.68))
        fillRect(context: &context, rect: CGRect(x: size.width * 0.18, y: 28, width: size.width * 0.64, height: size.height * 0.42), color: Color(red: 0.55, green: 0.76, blue: 0.42))

        let lean: CGFloat = mistake && progress > 0.7 ? 18 : 0
        let hip = CGPoint(x: size.width * 0.42 + lean, y: size.height * 0.62)
        fillCircle(context: &context, center: CGPoint(x: hip.x, y: hip.y - 36), radius: 10, color: GolfTheme.fairway)
        strokeLine(context: &context, from: CGPoint(x: hip.x, y: hip.y - 26), to: hip, color: GolfTheme.fairway, width: 4)
        strokeLine(context: &context, from: hip, to: CGPoint(x: hip.x - 12, y: hip.y + 28), color: GolfTheme.fairway, width: 3)
        strokeLine(context: &context, from: hip, to: CGPoint(x: hip.x + 12, y: hip.y + 28), color: GolfTheme.fairway, width: 3)

        let swing = sin(progress * .pi)
        strokeLine(
            context: &context,
            from: CGPoint(x: hip.x, y: hip.y - 20),
            to: CGPoint(x: hip.x + 28, y: hip.y - 20 - CGFloat(swing) * (mistake ? 48 : 32)),
            color: .primary,
            width: 3
        )

        fillRect(context: &context, rect: CGRect(x: 24, y: size.height * 0.86, width: size.width - 48, height: 8), color: .white.opacity(0.7))
        fillRect(
            context: &context,
            rect: CGRect(x: 24, y: size.height * 0.86, width: (size.width - 48) * CGFloat(progress), height: 8),
            color: mistake ? .red : GolfTheme.fairway
        )

        let start = CGPoint(x: size.width * 0.50, y: size.height * 0.58)
        let end = mistake ? CGPoint(x: size.width * 0.90, y: 40) : CGPoint(x: size.width * 0.52, y: 40)
        if progress > 0.55 {
            let ball = lerp(start, end, (progress - 0.55) / 0.45)
            strokeLine(context: &context, from: start, to: ball, color: mistake ? .red : GolfTheme.fairway, width: 2)
            fillCircle(context: &context, center: ball, radius: 5, color: .white)
        }
        label(context: &context, text: mistake ? "Over-swing: falls off, ball leaves the fairway" : "Smooth 75% swing, balanced finish", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - swingPath

    private static func drawSwingPath(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        switch variant {
        case "lag":
            drawPumpLag(mistake: mistake, progress: progress, context: &context, size: size)
        case "connection":
            drawTowelConnection(mistake: mistake, progress: progress, context: &context, size: size)
        default:
            drawHeadcoverPath(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawHeadcoverPath(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.80, green: 0.88, blue: 0.72))
        let ball = CGPoint(x: size.width * 0.50, y: size.height * 0.62)
        fillCircle(context: &context, center: ball, radius: 7, color: .white)
        fillRounded(context: &context, rect: CGRect(x: ball.x + 16, y: ball.y + 4, width: 22, height: 16), color: mistake && progress > 0.55 ? .red : .orange)

        let start = CGPoint(x: ball.x - 8, y: ball.y - 78)
        let mid = mistake ? CGPoint(x: ball.x + 46, y: ball.y - 28) : CGPoint(x: ball.x - 42, y: ball.y - 24)
        let end = mistake ? CGPoint(x: ball.x - 28, y: ball.y + 8) : CGPoint(x: ball.x + 40, y: ball.y - 6)
        let club = progress < 0.5
            ? lerp(start, mid, progress / 0.5)
            : lerp(mid, end, (progress - 0.5) / 0.5)
        strokeQuad(context: &context, from: start, control: mid, to: club, color: mistake ? .red : GolfTheme.fairway, width: 3)
        fillCircle(context: &context, center: club, radius: 5, color: .primary)
        if progress > 0.6 {
            let flightEnd = mistake ? CGPoint(x: size.width * 0.86, y: size.height * 0.28) : CGPoint(x: size.width * 0.78, y: size.height * 0.40)
            let flight = lerp(ball, flightEnd, (progress - 0.6) / 0.4)
            fillCircle(context: &context, center: flight, radius: 5, color: .white)
        }
        label(context: &context, text: mistake ? "Over the top: hits the headcover, slices" : "Drops inside, misses the headcover", at: CGPoint(x: 12, y: 14))
    }

    private static func drawPumpLag(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.78
        ground(context: &context, size: size, y: groundY)
        let hip = CGPoint(x: size.width * 0.46, y: size.height * 0.58)
        fillCircle(context: &context, center: CGPoint(x: hip.x, y: hip.y - 42), radius: 10, color: GolfTheme.fairway.opacity(0.45))
        strokeLine(context: &context, from: CGPoint(x: hip.x, y: hip.y - 32), to: hip, color: .primary, width: 3)

        let phase = progress
        let hands: CGPoint
        let clubHead: CGPoint
        if phase < 0.28 {
            hands = CGPoint(x: hip.x - 8, y: hip.y - 70)
            clubHead = mistake
                ? CGPoint(x: hip.x + 28, y: hip.y - 48)
                : CGPoint(x: hip.x - 36, y: hip.y - 78)
        } else if phase < 0.55 {
            hands = CGPoint(x: hip.x + 6, y: hip.y - 8)
            clubHead = mistake
                ? CGPoint(x: hip.x + 40, y: hip.y + 6)
                : CGPoint(x: hip.x - 28, y: hip.y - 10)
        } else {
            hands = CGPoint(x: hip.x + 18, y: hip.y - 4)
            clubHead = mistake
                ? CGPoint(x: hip.x + 46, y: hip.y + 10)
                : CGPoint(x: hip.x + 8, y: hip.y + 16)
        }
        strokeLine(context: &context, from: CGPoint(x: hip.x, y: hip.y - 24), to: hands, color: .primary, width: 3)
        strokeLine(context: &context, from: hands, to: clubHead, color: mistake ? .red : GolfTheme.fairway, width: 3)
        fillCircle(context: &context, center: hands, radius: 4, color: .primary)
        fillCircle(context: &context, center: clubHead, radius: 5, color: GolfTheme.fairway)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.62, y: groundY - 8), radius: 6, color: .white)
        label(context: &context, text: mistake ? "Casting: shaft angle opens early" : "Hinge held to hip height, then lag", at: CGPoint(x: 12, y: 14))
    }

    private static func drawTowelConnection(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.78
        ground(context: &context, size: size, y: groundY)
        let chest = CGPoint(x: size.width * 0.48, y: size.height * 0.46)
        fillCircle(context: &context, center: CGPoint(x: chest.x, y: chest.y - 28), radius: 11, color: GolfTheme.fairway.opacity(0.45))
        strokeLine(context: &context, from: CGPoint(x: chest.x, y: chest.y - 16), to: CGPoint(x: chest.x, y: chest.y + 28), color: .primary, width: 4)

        let swing = CGFloat(sin(progress * .pi))
        let leadElbow = mistake
            ? CGPoint(x: chest.x - 28, y: chest.y + 4 + swing * 6)
            : CGPoint(x: chest.x - 22, y: chest.y + 10)
        let leadHand = mistake
            ? CGPoint(x: chest.x - 18, y: chest.y + 28)
            : CGPoint(x: chest.x - 8 + swing * 36, y: chest.y + 18)
        strokeLine(context: &context, from: CGPoint(x: chest.x - 10, y: chest.y), to: leadElbow, color: .primary, width: 3)
        strokeLine(context: &context, from: leadElbow, to: leadHand, color: .primary, width: 3)
        strokeLine(context: &context, from: CGPoint(x: chest.x + 10, y: chest.y), to: CGPoint(x: chest.x + 24, y: chest.y + 16), color: .primary, width: 3)

        let towelY = mistake && progress > 0.45 ? chest.y + 36 : chest.y + 6
        fillRect(context: &context, rect: CGRect(x: chest.x - 20, y: towelY, width: 40, height: 10), color: mistake && progress > 0.45 ? .red : .white)
        label(context: &context, text: mistake ? "Chicken wing: towel falls" : "Arms and chest turn together", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - alignment

    private static func drawAlignment(variant: String, mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        if variant == "posture" {
            drawChairPosture(mistake: mistake, progress: progress, context: &context, size: size)
        } else {
            drawRailroad(mistake: mistake, progress: progress, context: &context, size: size)
        }
    }

    private static func drawRailroad(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.78, green: 0.87, blue: 0.68))
        strokeLine(context: &context, from: CGPoint(x: 28, y: size.height * 0.34), to: CGPoint(x: size.width - 28, y: size.height * 0.34), color: .white, width: 3)
        strokeLine(context: &context, from: CGPoint(x: 28, y: size.height * 0.62), to: CGPoint(x: size.width - 28, y: size.height * 0.62), color: .white, width: 3)
        flag(context: &context, at: CGPoint(x: size.width - 36, y: size.height * 0.34))
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.50, y: size.height * 0.34), radius: 6, color: .white)

        let feetY = size.height * 0.62
        let shoulderY = mistake ? size.height * 0.50 : size.height * 0.48
        strokeLine(
            context: &context,
            from: CGPoint(x: size.width * 0.28, y: feetY + (mistake ? 8 : 0)),
            to: CGPoint(x: size.width * 0.70, y: feetY - (mistake ? 10 : 0)),
            color: mistake ? .red : GolfTheme.fairway,
            width: 4
        )
        strokeLine(
            context: &context,
            from: CGPoint(x: size.width * 0.30, y: shoulderY + (mistake ? 12 : 0)),
            to: CGPoint(x: size.width * 0.68, y: shoulderY - (mistake ? 14 : 0)),
            color: mistake ? .orange : GolfTheme.fairway,
            width: 4
        )
        if progress > 0.4 {
            let start = CGPoint(x: size.width * 0.50, y: size.height * 0.34)
            let end = mistake ? CGPoint(x: size.width * 0.78, y: size.height * 0.22) : CGPoint(x: size.width * 0.86, y: size.height * 0.34)
            let ball = lerp(start, end, (progress - 0.4) / 0.6)
            fillCircle(context: &context, center: ball, radius: 5, color: .white)
        }
        label(context: &context, text: mistake ? "Feet right, shoulders open, path cuts across" : "Feet, hips, shoulders on the inner rail", at: CGPoint(x: 12, y: 14))
    }

    private static func drawChairPosture(mistake: Bool, progress: Double, context: inout GraphicsContext, size: CGSize) {
        sky(context: &context, size: size)
        let groundY = size.height * 0.78
        ground(context: &context, size: size, y: groundY)
        fillRect(context: &context, rect: CGRect(x: size.width * 0.58, y: size.height * 0.50, width: 34, height: 10), color: .brown)
        fillRect(context: &context, rect: CGRect(x: size.width * 0.84, y: size.height * 0.42, width: 8, height: 46), color: .brown)
        fillRect(context: &context, rect: CGRect(x: size.width * 0.60, y: size.height * 0.60, width: 6, height: 28), color: .brown)
        fillRect(context: &context, rect: CGRect(x: size.width * 0.82, y: size.height * 0.60, width: 6, height: 28), color: .brown)

        let thrust: CGFloat = mistake ? CGFloat(min(progress, 0.8)) * 22 : 0
        let stand: CGFloat = mistake ? CGFloat(min(progress, 0.8)) * 16 : 0
        let hip = CGPoint(x: size.width * 0.46 + thrust, y: size.height * 0.56 - stand)
        fillCircle(context: &context, center: CGPoint(x: hip.x - 4, y: hip.y - 40 + stand * 0.3), radius: 10, color: GolfTheme.fairway.opacity(0.5))
        strokeLine(context: &context, from: CGPoint(x: hip.x - 2, y: hip.y - 30), to: hip, color: .primary, width: 4)
        strokeLine(context: &context, from: hip, to: CGPoint(x: hip.x - 10, y: groundY - 4), color: .primary, width: 3)
        strokeLine(context: &context, from: hip, to: CGPoint(x: hip.x + 14, y: groundY - 4), color: .primary, width: 3)
        fillCircle(context: &context, center: CGPoint(x: size.width * 0.30, y: groundY - 8), radius: 6, color: .white)
        label(context: &context, text: mistake ? "Hips thrust, glutes leave the chair" : "Hips turn, glutes stay on the chair", at: CGPoint(x: 12, y: 14))
    }

    // MARK: - helpers

    private static func sky(context: inout GraphicsContext, size: CGSize) {
        fillRect(context: &context, rect: CGRect(origin: .zero, size: size), color: Color(red: 0.78, green: 0.88, blue: 0.94))
    }

    private static func ground(context: inout GraphicsContext, size: CGSize, y: CGFloat) {
        fillRect(context: &context, rect: CGRect(x: 0, y: y, width: size.width, height: size.height - y), color: Color(red: 0.45, green: 0.68, blue: 0.32))
    }

    private static func flag(context: inout GraphicsContext, at point: CGPoint) {
        strokeLine(context: &context, from: point, to: CGPoint(x: point.x, y: point.y + 22), color: .primary, width: 1.5)
        var path = Path()
        path.move(to: point)
        path.addLine(to: CGPoint(x: point.x + 12, y: point.y + 5))
        path.addLine(to: CGPoint(x: point.x, y: point.y + 10))
        context.fill(path, with: .color(.red))
    }

    private static func faceMark(context: inout GraphicsContext, at point: CGPoint, open: Bool) {
        fillRounded(context: &context, rect: CGRect(x: point.x, y: point.y, width: 28, height: 16), color: .gray)
        strokeLine(
            context: &context,
            from: CGPoint(x: point.x + 14, y: point.y + 8),
            to: CGPoint(x: point.x + 14 + (open ? 10 : 0), y: point.y - 10),
            color: open ? .red : GolfTheme.fairway,
            width: 2
        )
    }

    private static func mark(context: inout GraphicsContext, at point: CGPoint, ok: Bool) {
        context.draw(
            Text(ok ? "✓" : "✕").font(.caption.weight(.bold)).foregroundColor(ok ? GolfTheme.fairway : .red),
            at: point,
            anchor: .center
        )
    }

    private static func drawDottedArc(context: inout GraphicsContext, from: CGPoint, low: CGPoint, to: CGPoint, color: Color) {
        for i in 0..<18 {
            let t = Double(i) / 17.0
            let point = t < 0.5
                ? quad(from, CGPoint(x: (from.x + low.x) / 2, y: low.y), low, t / 0.5)
                : quad(low, CGPoint(x: (low.x + to.x) / 2, y: low.y), to, (t - 0.5) / 0.5)
            fillCircle(context: &context, center: point, radius: 1.6, color: color)
        }
    }

    private static func arcY(x: CGFloat, lowX: CGFloat, groundY: CGFloat, size: CGSize) -> CGFloat {
        let dx = abs(x - lowX) / size.width
        return groundY - 6 - dx * 90
    }

    private static func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
        let clamped = min(max(t, 0), 1)
        return CGPoint(x: a.x + (b.x - a.x) * CGFloat(clamped), y: a.y + (b.y - a.y) * CGFloat(clamped))
    }

    private static func quad(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ t: Double) -> CGPoint {
        let u = 1 - min(max(t, 0), 1)
        let tt = 1 - u
        return CGPoint(
            x: CGFloat(u * u) * a.x + CGFloat(2 * u * tt) * b.x + CGFloat(tt * tt) * c.x,
            y: CGFloat(u * u) * a.y + CGFloat(2 * u * tt) * b.y + CGFloat(tt * tt) * c.y
        )
    }

    private static func fillRect(context: inout GraphicsContext, rect: CGRect, color: Color) {
        context.fill(Path(rect), with: .color(color))
    }

    private static func fillRounded(context: inout GraphicsContext, rect: CGRect, color: Color) {
        context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(color))
    }

    private static func fillCircle(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        context.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(color))
    }

    private static func strokeRect(context: inout GraphicsContext, rect: CGRect, color: Color, width: CGFloat) {
        context.stroke(Path(rect), with: .color(color), lineWidth: width)
    }

    private static func strokeCircle(context: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color) {
        context.stroke(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(color), lineWidth: 2)
    }

    private static func strokeLine(context: inout GraphicsContext, from: CGPoint, to: CGPoint, color: Color, width: CGFloat) {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        context.stroke(path, with: .color(color), lineWidth: width)
    }

    private static func strokeQuad(context: inout GraphicsContext, from: CGPoint, control: CGPoint, to: CGPoint, color: Color, width: CGFloat) {
        var path = Path()
        path.move(to: from)
        path.addQuadCurve(to: to, control: control)
        context.stroke(path, with: .color(color), lineWidth: width)
    }

    private static func label(context: inout GraphicsContext, text: String, at point: CGPoint) {
        context.draw(Text(text).font(.caption.weight(.semibold)).foregroundColor(.primary), at: point, anchor: .topLeading)
    }

    private static func caption(context: inout GraphicsContext, text: String, at point: CGPoint) {
        context.draw(Text(text).font(.caption2).foregroundColor(.secondary), at: point, anchor: .topLeading)
    }
}

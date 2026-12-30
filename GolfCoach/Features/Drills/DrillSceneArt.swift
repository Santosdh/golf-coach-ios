import SwiftUI

struct SceneCallout {
    var text: String
    var target: CGPoint
    var visible: Bool
}

enum DrillSceneArt {
    static func rangeBackground(
        context: inout GraphicsContext,
        size: CGSize,
        palette: DrillScenePalette,
        groundY: CGFloat,
        overhead: Bool = false
    ) {
        if overhead {
            greenBackground(context: &context, size: size, palette: palette)
            return
        }

        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .linearGradient(
                Gradient(colors: [palette.skyTop, palette.skyBottom]),
                startPoint: CGPoint(x: size.width * 0.5, y: 0),
                endPoint: CGPoint(x: size.width * 0.5, y: groundY)
            )
        )

        cloud(context: &context, at: CGPoint(x: size.width * 0.22, y: groundY * 0.22), scale: 1.0, palette: palette)
        cloud(context: &context, at: CGPoint(x: size.width * 0.68, y: groundY * 0.16), scale: 0.78, palette: palette)

        var farHill = Path()
        farHill.move(to: CGPoint(x: 0, y: groundY - 34))
        farHill.addQuadCurve(to: CGPoint(x: size.width * 0.42, y: groundY - 46), control: CGPoint(x: size.width * 0.18, y: groundY - 62))
        farHill.addQuadCurve(to: CGPoint(x: size.width, y: groundY - 30), control: CGPoint(x: size.width * 0.74, y: groundY - 58))
        farHill.addLine(to: CGPoint(x: size.width, y: groundY))
        farHill.addLine(to: CGPoint(x: 0, y: groundY))
        context.fill(farHill, with: .color(palette.hill.opacity(0.72)))

        treeLine(context: &context, size: size, groundY: groundY - 8, palette: palette)

        var nearHill = Path()
        nearHill.move(to: CGPoint(x: 0, y: groundY - 16))
        nearHill.addQuadCurve(to: CGPoint(x: size.width * 0.5, y: groundY - 22), control: CGPoint(x: size.width * 0.24, y: groundY - 30))
        nearHill.addQuadCurve(to: CGPoint(x: size.width, y: groundY - 14), control: CGPoint(x: size.width * 0.78, y: groundY - 28))
        nearHill.addLine(to: CGPoint(x: size.width, y: groundY + 2))
        nearHill.addLine(to: CGPoint(x: 0, y: groundY + 2))
        context.fill(nearHill, with: .color(palette.hill))

        let turf = CGRect(x: 0, y: groundY, width: size.width, height: size.height - groundY)
        context.fill(Path(turf), with: .color(palette.turfLight))
        drawPerspectiveStripes(context: &context, rect: turf, palette: palette)
        context.fill(
            Path(CGRect(x: 0, y: groundY, width: size.width, height: 14)),
            with: .linearGradient(
                Gradient(colors: [palette.turfShadow.opacity(0.34), palette.turfShadow.opacity(0)]),
                startPoint: CGPoint(x: 0, y: groundY),
                endPoint: CGPoint(x: 0, y: groundY + 14)
            )
        )
        context.fill(
            Path(CGRect(x: 0, y: size.height - 18, width: size.width, height: 18)),
            with: .color(palette.turfShadow.opacity(0.16))
        )
    }

    static func greenBackground(context: inout GraphicsContext, size: CGSize, palette: DrillScenePalette) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.turfDark))
        let inset = CGRect(x: 10, y: 10, width: size.width - 20, height: size.height - 20)
        context.fill(Path(roundedRect: inset, cornerRadius: 18), with: .color(palette.turfLight))
        drawTurfStripes(context: &context, rect: inset, palette: palette, stripe: 22)
        context.stroke(Path(roundedRect: inset, cornerRadius: 18), with: .color(palette.turfShadow.opacity(0.28)), lineWidth: 8)
        for i in 0..<18 {
            let x = 18 + CGFloat((i * 47) % Int(max(size.width - 36, 1)))
            let y = 18 + CGFloat((i * 29) % Int(max(size.height - 36, 1)))
            context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2.2, height: 1.4)), with: .color(palette.turfDark.opacity(0.18)))
        }
    }

    static func ball(
        context: inout GraphicsContext,
        at point: CGPoint,
        palette: DrillScenePalette,
        radius: CGFloat = 9,
        compression: CGFloat = 0,
        airborne: Bool = false
    ) {
        let rx = radius * (1 + compression * 0.22)
        let ry = radius * (1 - compression * 0.18)
        if !airborne {
            context.fill(
                Path(ellipseIn: CGRect(x: point.x - rx * 1.05, y: point.y + ry * 0.42, width: rx * 2.1, height: ry * 0.62)),
                with: .color(palette.shadow)
            )
        }
        let rect = CGRect(x: point.x - rx, y: point.y - ry, width: rx * 2, height: ry * 2)
        context.fill(Path(ellipseIn: rect), with: .color(palette.ballShade))
        context.fill(
            Path(ellipseIn: rect.insetBy(dx: 1.1, dy: 1.1).offsetBy(dx: -0.6, dy: -0.7)),
            with: .color(palette.ball)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - rx * 0.42, y: point.y - ry * 0.58, width: rx * 0.52, height: ry * 0.38)),
            with: .color(palette.ballHighlight.opacity(0.92))
        )
        let dimples: [(CGFloat, CGFloat)] = [
            (-0.34, -0.08), (-0.12, -0.30), (0.16, -0.22), (0.32, 0.04),
            (0.10, 0.28), (-0.18, 0.26), (-0.02, 0.02), (0.22, 0.18)
        ]
        for dimple in dimples {
            let d = max(1.3, radius * 0.16)
            context.fill(
                Path(ellipseIn: CGRect(x: point.x + dimple.0 * radius - d / 2, y: point.y + dimple.1 * radius - d / 2, width: d, height: d)),
                with: .color(palette.dimple.opacity(0.55))
            )
        }
    }

    static func club(
        kind: ClubKind,
        hands: CGPoint,
        head: CGPoint,
        palette: DrillScenePalette,
        context: inout GraphicsContext
    ) {
        var shaft = Path()
        shaft.move(to: hands)
        shaft.addLine(to: head)
        context.stroke(shaft, with: .color(palette.metalDark), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
        context.stroke(shaft, with: .color(palette.shaft), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))

        let gripEnd = CGPoint(
            x: hands.x + (hands.x - head.x) * 0.16,
            y: hands.y + (hands.y - head.y) * 0.16
        )
        var grip = Path()
        grip.move(to: hands)
        grip.addLine(to: gripEnd)
        context.stroke(grip, with: .color(palette.grip), style: StrokeStyle(lineWidth: 5.2, lineCap: .round))

        let angle = atan2(head.y - hands.y, head.x - hands.x)
        var local = context
        local.translateBy(x: head.x, y: head.y)
        local.rotate(by: .radians(Double(angle) - .pi / 2))

        switch kind {
        case .iron, .wedge:
            let loft: CGFloat = kind == .wedge ? 13 : 9
            var hosel = Path()
            hosel.move(to: CGPoint(x: 0, y: -7))
            hosel.addLine(to: CGPoint(x: 1.5, y: 1))
            local.stroke(hosel, with: .color(palette.metalDark), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            var blade = Path()
            blade.move(to: CGPoint(x: -3, y: 0))
            blade.addLine(to: CGPoint(x: 15, y: 1.5))
            blade.addLine(to: CGPoint(x: 13.5, y: loft))
            blade.addLine(to: CGPoint(x: -4, y: loft - 1.5))
            blade.closeSubpath()
            local.fill(blade, with: .color(palette.metal))
            local.stroke(blade, with: .color(palette.metalDark), lineWidth: 0.9)
            var face = Path()
            face.move(to: CGPoint(x: -1, y: 2.2))
            face.addLine(to: CGPoint(x: 12, y: 3.2))
            local.stroke(face, with: .color(palette.metalDark.opacity(0.45)), lineWidth: 0.8)
        case .driver:
            local.fill(Path(ellipseIn: CGRect(x: -13, y: -7, width: 26, height: 16)), with: .color(palette.metalDark))
            local.fill(Path(ellipseIn: CGRect(x: -9, y: -5, width: 16, height: 10)), with: .color(palette.metal))
            local.fill(Path(ellipseIn: CGRect(x: -4, y: -3.5, width: 7, height: 4)), with: .color(palette.ballHighlight.opacity(0.35)))
        case .putter:
            local.fill(
                Path(roundedRect: CGRect(x: -14, y: -4.5, width: 28, height: 9), cornerRadius: 2.2),
                with: .color(palette.metalDark)
            )
            local.fill(Path(CGRect(x: -11, y: -1.6, width: 22, height: 2.2)), with: .color(palette.metal))
        }
    }

    static func towel(context: inout GraphicsContext, rect: CGRect, palette: DrillScenePalette, hit: Bool) {
        context.fill(
            Path(ellipseIn: CGRect(x: rect.minX + 2, y: rect.maxY - 3, width: rect.width - 2, height: 6)),
            with: .color(palette.shadow.opacity(0.7))
        )
        let color = hit ? palette.bad.opacity(0.88) : palette.towel
        var cloth = Path()
        cloth.move(to: CGPoint(x: rect.minX + 2, y: rect.minY + 3))
        cloth.addQuadCurve(to: CGPoint(x: rect.maxX - 1, y: rect.minY + 2), control: CGPoint(x: rect.midX, y: rect.minY - 1))
        cloth.addQuadCurve(to: CGPoint(x: rect.maxX - 3, y: rect.maxY - 1), control: CGPoint(x: rect.maxX + 1, y: rect.midY))
        cloth.addQuadCurve(to: CGPoint(x: rect.minX + 1, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.maxY + 2))
        cloth.closeSubpath()
        context.fill(cloth, with: .color(color))
        var fold = Path()
        fold.move(to: CGPoint(x: rect.minX + 7, y: rect.minY + 5))
        fold.addQuadCurve(to: CGPoint(x: rect.maxX - 8, y: rect.minY + 6), control: CGPoint(x: rect.midX, y: rect.minY + 8))
        fold.move(to: CGPoint(x: rect.minX + 8, y: rect.midY + 1))
        fold.addQuadCurve(to: CGPoint(x: rect.maxX - 7, y: rect.midY + 2), control: CGPoint(x: rect.midX, y: rect.maxY - 2))
        context.stroke(fold, with: .color(palette.towelFold), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
        context.stroke(cloth, with: .color(palette.towelFold.opacity(0.9)), lineWidth: 1)
    }

    static func headcover(context: inout GraphicsContext, rect: CGRect, palette: DrillScenePalette, hit: Bool) {
        context.fill(
            Path(ellipseIn: CGRect(x: rect.minX, y: rect.maxY - 3, width: rect.width, height: 6)),
            with: .color(palette.shadow)
        )
        let body = Path(roundedRect: rect, cornerRadius: 6)
        context.fill(body, with: .color(hit ? palette.bad.opacity(0.85) : palette.shirt))
        context.fill(
            Path(roundedRect: CGRect(x: rect.minX + 4, y: rect.minY + 3, width: rect.width - 8, height: 5), cornerRadius: 2),
            with: .color(palette.flag.opacity(0.85))
        )
        context.stroke(body, with: .color(palette.ink.opacity(0.25)), lineWidth: 1)
    }

    static func hole(context: inout GraphicsContext, at point: CGPoint, palette: DrillScenePalette, flag: Bool = true, scale: CGFloat = 1) {
        let cupW = 18 * scale
        let cupH = 9 * scale
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - cupW / 2 - 2, y: point.y - cupH / 2 - 1, width: cupW + 4, height: cupH + 3)),
            with: .color(palette.turfShadow.opacity(0.35))
        )
        context.fill(Path(ellipseIn: CGRect(x: point.x - cupW / 2, y: point.y - cupH / 2, width: cupW, height: cupH)), with: .color(palette.cup))
        context.stroke(
            Path(ellipseIn: CGRect(x: point.x - cupW / 2, y: point.y - cupH / 2, width: cupW, height: cupH)),
            with: .color(palette.inkMuted.opacity(0.45)),
            lineWidth: 1.1
        )
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - cupW * 0.28, y: point.y - cupH * 0.18, width: cupW * 0.56, height: cupH * 0.42)),
            with: .color(Color.black.opacity(0.35))
        )
        if flag {
            let stickTop = point.y - 42 * scale
            var stick = Path()
            stick.move(to: point)
            stick.addLine(to: CGPoint(x: point.x, y: stickTop))
            context.stroke(stick, with: .color(palette.ink), style: StrokeStyle(lineWidth: 1.8 * scale, lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: point.x - 2.2 * scale, y: stickTop - 2.2 * scale, width: 4.4 * scale, height: 4.4 * scale)), with: .color(palette.flag))
            var cloth = Path()
            cloth.move(to: CGPoint(x: point.x, y: stickTop))
            cloth.addQuadCurve(to: CGPoint(x: point.x + 20 * scale, y: stickTop + 8 * scale), control: CGPoint(x: point.x + 12 * scale, y: stickTop + 1 * scale))
            cloth.addQuadCurve(to: CGPoint(x: point.x, y: stickTop + 16 * scale), control: CGPoint(x: point.x + 11 * scale, y: stickTop + 14 * scale))
            context.fill(cloth, with: .color(palette.flag))
        }
    }

    static func alignmentStick(context: inout GraphicsContext, from: CGPoint, to: CGPoint, palette: DrillScenePalette) {
        var shadow = Path()
        shadow.move(to: CGPoint(x: from.x + 1.5, y: from.y + 1.5))
        shadow.addLine(to: CGPoint(x: to.x + 1.5, y: to.y + 1.5))
        context.stroke(shadow, with: .color(palette.shadow), style: StrokeStyle(lineWidth: 4.4, lineCap: .round))
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        context.stroke(path, with: .color(palette.stick), style: StrokeStyle(lineWidth: 4.2, lineCap: .round))
        context.stroke(path, with: .color(Color.white.opacity(0.28)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
    }

    static func tee(context: inout GraphicsContext, at point: CGPoint, palette: DrillScenePalette) {
        var path = Path()
        path.move(to: CGPoint(x: point.x, y: point.y + 1))
        path.addLine(to: CGPoint(x: point.x, y: point.y + 16))
        context.stroke(path, with: .color(palette.tee), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        context.fill(Path(ellipseIn: CGRect(x: point.x - 4.5, y: point.y - 2.4, width: 9, height: 4.2)), with: .color(palette.tee))
        context.fill(Path(ellipseIn: CGRect(x: point.x - 2.2, y: point.y - 1.4, width: 4.4, height: 2.2)), with: .color(palette.towelFold.opacity(0.5)))
    }

    static func sand(context: inout GraphicsContext, rect: CGRect, palette: DrillScenePalette) {
        context.fill(Path(rect), with: .color(palette.sand))
        context.fill(
            Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: 10)),
            with: .color(palette.sandGrain.opacity(0.28))
        )
        for i in 0..<42 {
            let x = rect.minX + CGFloat((i * 37) % Int(max(rect.width, 1)))
            let y = rect.minY + 6 + CGFloat((i * 19) % Int(max(rect.height - 8, 1)))
            context.fill(
                Path(ellipseIn: CGRect(x: x, y: y, width: i.isMultiple(of: 3) ? 2.2 : 1.5, height: 1.2)),
                with: .color(palette.sandGrain.opacity(0.5))
            )
        }
    }

    static func trail(
        context: inout GraphicsContext,
        points: [CGPoint],
        palette: DrillScenePalette,
        mistake: Bool
    ) {
        guard points.count > 1 else { return }
        var path = Path()
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(
            path,
            with: .color(mistake ? palette.bad.opacity(0.62) : palette.trail),
            style: StrokeStyle(lineWidth: 2.4, lineCap: .round, dash: [4, 3.5])
        )
    }

    static func particles(
        context: inout GraphicsContext,
        origin: CGPoint,
        progress: Double,
        palette: DrillScenePalette,
        kind: ParticleKind,
        enabled: Bool
    ) {
        guard enabled, progress > 0, progress < 1 else { return }
        let count = kind == .sand ? 10 : 8
        for i in 0..<count {
            let seed = Double(i) * 0.73
            let angle = -1.05 + seed * 0.38
            let dist = CGFloat(progress) * (kind == .sand ? 34 : 26) * (0.55 + CGFloat(i % 3) * 0.22)
            let point = CGPoint(
                x: origin.x + CGFloat(cos(angle)) * dist + CGFloat(i - count / 2) * 1.4,
                y: origin.y + CGFloat(sin(angle)) * dist - CGFloat(progress) * 10 + CGFloat(progress * progress) * 16
            )
            let color = kind == .sand ? palette.sandGrain : palette.turfDark
            context.fill(
                Path(ellipseIn: CGRect(x: point.x, y: point.y, width: kind == .sand ? 2.8 : 2.3, height: 1.8)),
                with: .color(color.opacity(1 - progress))
            )
        }
    }

    static func callouts(
        context: inout GraphicsContext,
        items: [SceneCallout],
        size: CGSize,
        palette: DrillScenePalette
    ) {
        let visible = items.filter(\.visible)
        guard !visible.isEmpty else { return }

        var x: CGFloat = 12
        var y: CGFloat = 34
        var rowHeight: CGFloat = 0
        for item in visible {
            let resolved = context.resolve(Text(item.text).font(.caption2.weight(.semibold)).foregroundColor(palette.ink))
            let textSize = resolved.measure(in: CGSize(width: min(210, size.width - 36), height: 44))
            let boxW = textSize.width + 14
            let boxH = textSize.height + 8
            if x + boxW > size.width - 36 {
                x = 12
                y += rowHeight + 6
                rowHeight = 0
            }
            let box = CGRect(x: x, y: y, width: boxW, height: boxH)
            let start = leaderStart(from: box, to: item.target)
            var line = Path()
            line.move(to: start)
            line.addLine(to: item.target)
            context.stroke(line, with: .color(palette.inkMuted.opacity(0.72)), style: StrokeStyle(lineWidth: 1.15, lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: item.target.x - 2.4, y: item.target.y - 2.4, width: 4.8, height: 4.8)), with: .color(palette.ink.opacity(0.85)))
            context.fill(Path(roundedRect: box, cornerRadius: 7), with: .color(palette.calloutFill))
            context.stroke(Path(roundedRect: box, cornerRadius: 7), with: .color(palette.inkMuted.opacity(0.18)), lineWidth: 0.8)
            context.draw(resolved, at: CGPoint(x: box.minX + 7, y: box.minY + 4), anchor: .topLeading)
            x += boxW + 8
            rowHeight = max(rowHeight, boxH)
        }
    }

    static func verdict(
        context: inout GraphicsContext,
        size: CGSize,
        mistake: Bool,
        palette: DrillScenePalette
    ) {
        let center = CGPoint(x: size.width - 22, y: 22)
        context.fill(Path(ellipseIn: CGRect(x: center.x - 13, y: center.y - 13, width: 26, height: 26)), with: .color(mistake ? palette.bad : palette.good))
        context.draw(
            Text(mistake ? "✕" : "✓").font(.caption.weight(.bold)).foregroundColor(.white),
            at: center,
            anchor: .center
        )
    }

    static func ease(_ t: Double) -> Double {
        let x = min(max(t, 0), 1)
        return x * x * (3 - 2 * x)
    }

    static func easeOut(_ t: Double) -> Double {
        let x = min(max(t, 0), 1)
        return 1 - (1 - x) * (1 - x)
    }

    private static func leaderStart(from box: CGRect, to target: CGPoint) -> CGPoint {
        let cx = min(max(target.x, box.minX + 8), box.maxX - 8)
        if target.y >= box.maxY { return CGPoint(x: cx, y: box.maxY) }
        if target.y <= box.minY { return CGPoint(x: cx, y: box.minY) }
        return CGPoint(x: target.x < box.midX ? box.minX : box.maxX, y: box.midY)
    }

    private static func drawTurfStripes(context: inout GraphicsContext, rect: CGRect, palette: DrillScenePalette, stripe: CGFloat) {
        var x = rect.minX
        var dark = false
        while x < rect.maxX {
            if dark {
                context.fill(Path(CGRect(x: x, y: rect.minY, width: stripe, height: rect.height)), with: .color(palette.turfDark.opacity(0.28)))
            }
            dark.toggle()
            x += stripe
        }
    }

    private static func drawPerspectiveStripes(context: inout GraphicsContext, rect: CGRect, palette: DrillScenePalette) {
        let bands = 7
        for i in 0..<bands {
            let t0 = CGFloat(i) / CGFloat(bands)
            let t1 = CGFloat(i + 1) / CGFloat(bands)
            let y0 = rect.minY + rect.height * t0 * t0
            let y1 = rect.minY + rect.height * t1 * t1
            if i.isMultiple(of: 2) {
                context.fill(Path(CGRect(x: rect.minX, y: y0, width: rect.width, height: max(y1 - y0, 1))), with: .color(palette.turfDark.opacity(0.22)))
            }
        }
    }

    private static func treeLine(context: inout GraphicsContext, size: CGSize, groundY: CGFloat, palette: DrillScenePalette) {
        for i in 0..<11 {
            let x = size.width * (0.04 + CGFloat(i) * 0.095)
            let scale: CGFloat = i.isMultiple(of: 3) ? 1.15 : (i.isMultiple(of: 2) ? 0.92 : 0.78)
            tree(context: &context, at: CGPoint(x: x, y: groundY), palette: palette, scale: scale)
        }
    }

    private static func tree(context: inout GraphicsContext, at point: CGPoint, palette: DrillScenePalette, scale: CGFloat) {
        context.fill(
            Path(CGRect(x: point.x - 1.6 * scale, y: point.y - 12 * scale, width: 3.2 * scale, height: 12 * scale)),
            with: .color(palette.turfShadow)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - 11 * scale, y: point.y - 30 * scale, width: 22 * scale, height: 20 * scale)),
            with: .color(palette.tree)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - 8 * scale, y: point.y - 36 * scale, width: 16 * scale, height: 16 * scale)),
            with: .color(palette.tree.opacity(0.92))
        )
        context.fill(
            Path(ellipseIn: CGRect(x: point.x - 5 * scale, y: point.y - 28 * scale, width: 8 * scale, height: 7 * scale)),
            with: .color(palette.hill.opacity(0.35))
        )
    }

    private static func cloud(context: inout GraphicsContext, at point: CGPoint, scale: CGFloat, palette: DrillScenePalette) {
        let color = palette.ballHighlight.opacity(0.42)
        context.fill(Path(ellipseIn: CGRect(x: point.x - 18 * scale, y: point.y - 7 * scale, width: 28 * scale, height: 14 * scale)), with: .color(color))
        context.fill(Path(ellipseIn: CGRect(x: point.x - 6 * scale, y: point.y - 12 * scale, width: 24 * scale, height: 16 * scale)), with: .color(color))
        context.fill(Path(ellipseIn: CGRect(x: point.x + 8 * scale, y: point.y - 6 * scale, width: 20 * scale, height: 12 * scale)), with: .color(color))
    }
}

enum ParticleKind {
    case turf
    case sand
}

import SwiftUI

enum GolferView {
    case faceOn
    case downTheLine
}

struct GolferPose {
    var head: CGPoint
    var neck: CGPoint
    var chest: CGPoint
    var pelvis: CGPoint
    var leadShoulder: CGPoint
    var leadElbow: CGPoint
    var leadHand: CGPoint
    var trailShoulder: CGPoint
    var trailElbow: CGPoint
    var trailHand: CGPoint
    var leadHip: CGPoint
    var leadKnee: CGPoint
    var leadFoot: CGPoint
    var trailHip: CGPoint
    var trailKnee: CGPoint
    var trailFoot: CGPoint
    var clubHead: CGPoint

    static func lerp(_ a: GolferPose, _ b: GolferPose, _ t: Double) -> GolferPose {
        GolferPose(
            head: mix(a.head, b.head, t),
            neck: mix(a.neck, b.neck, t),
            chest: mix(a.chest, b.chest, t),
            pelvis: mix(a.pelvis, b.pelvis, t),
            leadShoulder: mix(a.leadShoulder, b.leadShoulder, t),
            leadElbow: mix(a.leadElbow, b.leadElbow, t),
            leadHand: mix(a.leadHand, b.leadHand, t),
            trailShoulder: mix(a.trailShoulder, b.trailShoulder, t),
            trailElbow: mix(a.trailElbow, b.trailElbow, t),
            trailHand: mix(a.trailHand, b.trailHand, t),
            leadHip: mix(a.leadHip, b.leadHip, t),
            leadKnee: mix(a.leadKnee, b.leadKnee, t),
            leadFoot: mix(a.leadFoot, b.leadFoot, t),
            trailHip: mix(a.trailHip, b.trailHip, t),
            trailKnee: mix(a.trailKnee, b.trailKnee, t),
            trailFoot: mix(a.trailFoot, b.trailFoot, t),
            clubHead: mix(a.clubHead, b.clubHead, t)
        )
    }

    private static func mix(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
        let u = CGFloat(min(max(t, 0), 1))
        return CGPoint(x: a.x + (b.x - a.x) * u, y: a.y + (b.y - a.y) * u)
    }
}

enum DrillGolfer {
    static func swingPose(
        progress: Double,
        origin: CGPoint,
        scale: CGFloat,
        view: GolferView,
        mistake: Bool,
        halfSwing: Bool = false
    ) -> GolferPose {
        let keys: [(Double, GolferPose)] = view == .faceOn
            ? faceOnKeys(origin: origin, scale: scale, mistake: mistake, halfSwing: halfSwing)
            : downTheLineKeys(origin: origin, scale: scale, mistake: mistake)
        let t = min(max(progress, 0), 1)
        for index in 0..<(keys.count - 1) {
            let (t0, p0) = keys[index]
            let (t1, p1) = keys[index + 1]
            if t <= t1 || index == keys.count - 2 {
                let local = t1 == t0 ? 1 : (t - t0) / (t1 - t0)
                return GolferPose.lerp(p0, p1, ease(local))
            }
        }
        return keys.last!.1
    }

    static func draw(
        pose: GolferPose,
        palette: DrillScenePalette,
        context: inout GraphicsContext,
        club: ClubKind? = nil,
        clubHead: CGPoint? = nil,
        view: GolferView = .faceOn
    ) {
        let limbScale: CGFloat = view == .downTheLine ? 0.92 : 1
        limb(context: &context, from: pose.trailHip, to: pose.trailKnee, color: palette.pants, width: 8.2 * limbScale)
        limb(context: &context, from: pose.trailKnee, to: pose.trailFoot, color: palette.pants, width: 7.0 * limbScale)
        limb(context: &context, from: pose.leadHip, to: pose.leadKnee, color: palette.pants, width: 8.4 * limbScale)
        limb(context: &context, from: pose.leadKnee, to: pose.leadFoot, color: palette.pants, width: 7.2 * limbScale)
        shoe(context: &context, at: pose.trailFoot, palette: palette, facing: view == .faceOn ? -1 : 0.2)
        shoe(context: &context, at: pose.leadFoot, palette: palette, facing: view == .faceOn ? 1 : 0.2)

        var torso = Path()
        torso.move(to: pose.leadShoulder)
        torso.addQuadCurve(to: pose.trailShoulder, control: CGPoint(x: pose.chest.x, y: pose.chest.y - 6))
        torso.addLine(to: pose.trailHip)
        torso.addQuadCurve(to: pose.leadHip, control: CGPoint(x: pose.pelvis.x, y: pose.pelvis.y + 5))
        torso.closeSubpath()
        context.fill(torso, with: .color(palette.shirt))
        var collar = Path()
        collar.move(to: CGPoint(x: pose.chest.x - 5, y: pose.chest.y - 2))
        collar.addQuadCurve(to: CGPoint(x: pose.chest.x + 5, y: pose.chest.y - 2), control: CGPoint(x: pose.chest.x, y: pose.chest.y + 4))
        context.stroke(collar, with: .color(palette.shirt.opacity(0.55)), lineWidth: 1.4)

        limb(context: &context, from: pose.neck, to: pose.head, color: palette.skin, width: 5.4)
        limb(context: &context, from: pose.trailShoulder, to: pose.trailElbow, color: palette.shirt, width: 6.6 * limbScale)
        limb(context: &context, from: pose.trailElbow, to: pose.trailHand, color: palette.skin, width: 5.2 * limbScale)
        limb(context: &context, from: pose.leadShoulder, to: pose.leadElbow, color: palette.shirt, width: 6.8 * limbScale)
        limb(context: &context, from: pose.leadElbow, to: pose.leadHand, color: palette.skin, width: 5.4 * limbScale)

        context.fill(Path(ellipseIn: CGRect(x: pose.leadHand.x - 3.4, y: pose.leadHand.y - 3.4, width: 6.8, height: 6.8)), with: .color(palette.skin))
        context.fill(Path(ellipseIn: CGRect(x: pose.trailHand.x - 3.2, y: pose.trailHand.y - 3.2, width: 6.4, height: 6.4)), with: .color(palette.skin))

        context.fill(Path(ellipseIn: CGRect(x: pose.head.x - 10, y: pose.head.y - 11.5, width: 20, height: 22)), with: .color(palette.skin))
        var cap = Path()
        cap.addArc(center: CGPoint(x: pose.head.x, y: pose.head.y - 5), radius: 9.2, startAngle: .degrees(198), endAngle: .degrees(342), clockwise: false)
        context.stroke(cap, with: .color(palette.shirt), style: StrokeStyle(lineWidth: 4.2, lineCap: .round))
        var brim = Path()
        brim.move(to: CGPoint(x: pose.head.x + 2, y: pose.head.y - 6))
        brim.addLine(to: CGPoint(x: pose.head.x + 12, y: pose.head.y - 4))
        context.stroke(brim, with: .color(palette.shirt), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))

        if let club {
            let hands = midpoint(pose.leadHand, pose.trailHand)
            DrillSceneArt.club(
                kind: club,
                hands: hands,
                head: clubHead ?? pose.clubHead,
                palette: palette,
                context: &context
            )
        }
    }

    static func hands(_ pose: GolferPose) -> CGPoint {
        midpoint(pose.leadHand, pose.trailHand)
    }

    private static func faceOnKeys(origin: CGPoint, scale: CGFloat, mistake: Bool, halfSwing: Bool) -> [(Double, GolferPose)] {
        let address = faceOnAddress(origin: origin, scale: scale)
        let top = faceOnTop(origin: origin, scale: scale, halfSwing: halfSwing)
        var impact = faceOnImpact(origin: origin, scale: scale, hangBack: mistake)
        var finish = faceOnFinish(origin: origin, scale: scale, fallOff: mistake)
        if mistake {
            impact.leadHand.x -= 7 * scale
            finish.pelvis.x += 8 * scale
        }
        return [(0, address), (0.28, faceOnTakeaway(origin: origin, scale: scale)), (0.46, top), (0.62, impact), (1, finish)]
    }

    private static func downTheLineKeys(origin: CGPoint, scale: CGFloat, mistake: Bool) -> [(Double, GolferPose)] {
        [
            (0, dtlAddress(origin: origin, scale: scale, open: mistake)),
            (0.30, dtlTop(origin: origin, scale: scale)),
            (0.58, dtlImpact(origin: origin, scale: scale, earlyExtend: mistake)),
            (1, dtlFinish(origin: origin, scale: scale, standUp: mistake)),
        ]
    }

    private static func faceOnAddress(origin: CGPoint, scale: CGFloat) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: 3, y: -108), chest: CGPoint(x: 1, y: -78), pelvis: CGPoint(x: 0, y: -46),
            leadHand: CGPoint(x: 16, y: -40), trailHand: CGPoint(x: 11, y: -37),
            leadElbow: CGPoint(x: 14, y: -58), trailElbow: CGPoint(x: -8, y: -56),
            leadFoot: CGPoint(x: 20, y: 0), trailFoot: CGPoint(x: -18, y: 0),
            clubHead: CGPoint(x: 54, y: 2)
        )
    }

    private static func faceOnTakeaway(origin: CGPoint, scale: CGFloat) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: 1, y: -108), chest: CGPoint(x: -1, y: -78), pelvis: CGPoint(x: -1, y: -46),
            leadHand: CGPoint(x: -6, y: -48), trailHand: CGPoint(x: -12, y: -45),
            leadElbow: CGPoint(x: 6, y: -62), trailElbow: CGPoint(x: -18, y: -58),
            leadFoot: CGPoint(x: 20, y: 0), trailFoot: CGPoint(x: -18, y: 0),
            clubHead: CGPoint(x: -28, y: -18)
        )
    }

    private static func faceOnTop(origin: CGPoint, scale: CGFloat, halfSwing: Bool) -> GolferPose {
        let handY: CGFloat = halfSwing ? -78 : -112
        return pose(
            origin: origin, scale: scale,
            head: CGPoint(x: -1, y: -107), chest: CGPoint(x: -4, y: -78), pelvis: CGPoint(x: -2, y: -46),
            leadHand: CGPoint(x: -20, y: handY), trailHand: CGPoint(x: -26, y: handY + 4),
            leadElbow: CGPoint(x: -8, y: handY + 18), trailElbow: CGPoint(x: -28, y: handY + 20),
            leadFoot: CGPoint(x: 20, y: 0), trailFoot: CGPoint(x: -18, y: 0),
            clubHead: CGPoint(x: halfSwing ? -34 : -42, y: halfSwing ? -58 : -92)
        )
    }

    private static func faceOnImpact(origin: CGPoint, scale: CGFloat, hangBack: Bool) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: hangBack ? -3 : 2, y: -105),
            chest: CGPoint(x: hangBack ? -1 : 5, y: -76),
            pelvis: CGPoint(x: hangBack ? -4 : 7, y: -46),
            leadHand: CGPoint(x: hangBack ? 6 : 18, y: -42),
            trailHand: CGPoint(x: hangBack ? 1 : 13, y: -39),
            leadElbow: CGPoint(x: 12, y: -58), trailElbow: CGPoint(x: -2, y: -54),
            leadFoot: CGPoint(x: 20, y: 0), trailFoot: CGPoint(x: -16, y: hangBack ? 0 : -3),
            clubHead: CGPoint(x: hangBack ? 28 : 58, y: 2)
        )
    }

    private static func faceOnFinish(origin: CGPoint, scale: CGFloat, fallOff: Bool) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: fallOff ? 12 : 5, y: fallOff ? -98 : -106),
            chest: fallOff ? CGPoint(x: 12, y: -74) : CGPoint(x: 7, y: -76),
            pelvis: CGPoint(x: fallOff ? 12 : 8, y: -46),
            leadHand: CGPoint(x: 16, y: -104), trailHand: CGPoint(x: 10, y: -100),
            leadElbow: CGPoint(x: 18, y: -86), trailElbow: CGPoint(x: 2, y: -82),
            leadFoot: CGPoint(x: 20, y: 0), trailFoot: CGPoint(x: -8, y: fallOff ? 2 : -8),
            clubHead: CGPoint(x: 28, y: -88)
        )
    }

    private static func dtlAddress(origin: CGPoint, scale: CGFloat, open: Bool) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: 4, y: -104), chest: CGPoint(x: 1, y: -74), pelvis: CGPoint(x: -2, y: -44),
            leadHand: CGPoint(x: 12, y: -38), trailHand: CGPoint(x: 7, y: -35),
            leadElbow: CGPoint(x: 8, y: -54), trailElbow: CGPoint(x: -6, y: -52),
            leadFoot: CGPoint(x: 12, y: 0), trailFoot: CGPoint(x: -14, y: open ? 5 : 0),
            clubHead: CGPoint(x: 18, y: 2),
            shoulder: 8, hip: 6
        )
    }

    private static func dtlTop(origin: CGPoint, scale: CGFloat) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: 1, y: -104), chest: CGPoint(x: -4, y: -74), pelvis: CGPoint(x: -4, y: -44),
            leadHand: CGPoint(x: -8, y: -108), trailHand: CGPoint(x: -14, y: -102),
            leadElbow: CGPoint(x: -2, y: -86), trailElbow: CGPoint(x: -16, y: -80),
            leadFoot: CGPoint(x: 12, y: 0), trailFoot: CGPoint(x: -14, y: 0),
            clubHead: CGPoint(x: -18, y: -86),
            shoulder: 8, hip: 6
        )
    }

    private static func dtlImpact(origin: CGPoint, scale: CGFloat, earlyExtend: Bool) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: earlyExtend ? 10 : 3, y: earlyExtend ? -96 : -102),
            chest: CGPoint(x: earlyExtend ? 10 : 3, y: earlyExtend ? -68 : -74),
            pelvis: CGPoint(x: earlyExtend ? 10 : -1, y: earlyExtend ? -38 : -44),
            leadHand: CGPoint(x: 14, y: -38), trailHand: CGPoint(x: 9, y: -35),
            leadElbow: CGPoint(x: 10, y: -54), trailElbow: CGPoint(x: -2, y: -52),
            leadFoot: CGPoint(x: 12, y: 0), trailFoot: CGPoint(x: -12, y: 0),
            clubHead: CGPoint(x: 20, y: 2),
            shoulder: 8, hip: 6
        )
    }

    private static func dtlFinish(origin: CGPoint, scale: CGFloat, standUp: Bool) -> GolferPose {
        pose(
            origin: origin, scale: scale,
            head: CGPoint(x: standUp ? 12 : 5, y: standUp ? -94 : -102),
            chest: CGPoint(x: 7, y: -72), pelvis: CGPoint(x: standUp ? 9 : 1, y: -42),
            leadHand: CGPoint(x: 2, y: -104), trailHand: CGPoint(x: -3, y: -100),
            leadElbow: CGPoint(x: 8, y: -84), trailElbow: CGPoint(x: -6, y: -80),
            leadFoot: CGPoint(x: 12, y: 0), trailFoot: CGPoint(x: -6, y: -6),
            clubHead: CGPoint(x: 10, y: -84),
            shoulder: 8, hip: 6
        )
    }

    private static func pose(
        origin: CGPoint,
        scale: CGFloat,
        head: CGPoint,
        chest: CGPoint,
        pelvis: CGPoint,
        leadHand: CGPoint,
        trailHand: CGPoint,
        leadElbow: CGPoint,
        trailElbow: CGPoint,
        leadFoot: CGPoint,
        trailFoot: CGPoint,
        clubHead: CGPoint,
        shoulder: CGFloat = 13,
        hip: CGFloat = 9
    ) -> GolferPose {
        func p(_ point: CGPoint) -> CGPoint {
            CGPoint(x: origin.x + point.x * scale, y: origin.y + point.y * scale)
        }
        let leadShoulder = CGPoint(x: chest.x + shoulder, y: chest.y + 1)
        let trailShoulder = CGPoint(x: chest.x - shoulder, y: chest.y + 2)
        let leadHip = CGPoint(x: pelvis.x + hip, y: pelvis.y)
        let trailHip = CGPoint(x: pelvis.x - hip, y: pelvis.y)
        return GolferPose(
            head: p(head),
            neck: p(CGPoint(x: (head.x + chest.x) / 2, y: chest.y - 12)),
            chest: p(chest),
            pelvis: p(pelvis),
            leadShoulder: p(leadShoulder),
            leadElbow: p(leadElbow),
            leadHand: p(leadHand),
            trailShoulder: p(trailShoulder),
            trailElbow: p(trailElbow),
            trailHand: p(trailHand),
            leadHip: p(leadHip),
            leadKnee: p(CGPoint(x: (leadHip.x + leadFoot.x) / 2 + 2, y: -20)),
            leadFoot: p(leadFoot),
            trailHip: p(trailHip),
            trailKnee: p(CGPoint(x: (trailHip.x + trailFoot.x) / 2 - 2, y: -20)),
            trailFoot: p(trailFoot),
            clubHead: p(clubHead)
        )
    }

    private static func limb(context: inout GraphicsContext, from: CGPoint, to: CGPoint, color: Color, width: CGFloat) {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private static func shoe(context: inout GraphicsContext, at point: CGPoint, palette: DrillScenePalette, facing: CGFloat) {
        let width: CGFloat = 16
        let x = facing >= 0 ? point.x - 5 : point.x - width + 5
        context.fill(
            Path(roundedRect: CGRect(x: x, y: point.y - 3.5, width: width, height: 6), cornerRadius: 2.4),
            with: .color(palette.shoe)
        )
    }

    private static func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    private static func ease(_ t: Double) -> Double {
        let x = min(max(t, 0), 1)
        return x * x * (3 - 2 * x)
    }
}

enum ClubKind {
    case iron
    case wedge
    case driver
    case putter
}

import Foundation
import GolfCore

enum DrillScenePlayback {
    static let duration: Double = 5.2
    static let keyMoment: Double = 0.50
    static let slowStart: Double = 0.40
    static let slowEnd: Double = 0.62

    /// Maps linear playback time onto scene progress, stretching the key window.
    static func sceneProgress(linear: Double, autoSlowMo: Bool) -> Double {
        let t = min(max(linear, 0), 1)
        guard autoSlowMo else { return t }
        let slowSpan = (slowEnd - slowStart) * 2.4
        let head = slowStart
        let tail = 1 - slowEnd
        let total = head + slowSpan + tail
        let scaled = t * total
        if scaled <= head { return scaled }
        if scaled <= head + slowSpan {
            return slowStart + (scaled - head) / 2.4
        }
        return slowEnd + (scaled - head - slowSpan)
    }

    static func zoom(for progress: Double, reduceMotion: Bool) -> CGFloat {
        guard !reduceMotion else { return 1 }
        let distance = abs(progress - keyMoment)
        if distance > 0.16 { return 1 }
        let closeness = 1 - distance / 0.16
        return 1 + 0.08 * CGFloat(closeness)
    }

    static func keyFocus(for spec: DrillAnimationSpec, size: CGSize) -> CGPoint {
        switch spec.scene {
        case .lowPoint:
            return CGPoint(x: size.width * 0.56, y: size.height * 0.66)
        case .bunkerEntry:
            return CGPoint(x: size.width * 0.48, y: size.height * 0.64)
        case .landingSpot:
            return CGPoint(x: size.width * 0.56, y: size.height * 0.66)
        case .puttLag:
            return CGPoint(x: size.width * 0.62, y: size.height * 0.42)
        case .startLine:
            return CGPoint(x: size.width * 0.50, y: size.height * 0.48)
        case .tempo, .swingPath, .alignment:
            return CGPoint(x: size.width * 0.50, y: size.height * 0.52)
        }
    }
}

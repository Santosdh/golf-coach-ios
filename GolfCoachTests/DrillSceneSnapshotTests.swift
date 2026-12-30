import GolfCore
import SwiftUI
import UIKit
import XCTest
@testable import GolfCoach

@MainActor
final class DrillSceneSnapshotTests: XCTestCase {
    func testPlaybackSlowMoStretchesTheKeyWindow() {
        let slowed = DrillScenePlayback.sceneProgress(linear: 0.55, autoSlowMo: true)
        let raw = DrillScenePlayback.sceneProgress(linear: 0.55, autoSlowMo: false)
        XCTAssertEqual(raw, 0.55, accuracy: 0.0001)
        XCTAssertLessThan(slowed, raw)
        XCTAssertEqual(DrillScenePlayback.zoom(for: 0.50, reduceMotion: false), 1.08, accuracy: 0.001)
        XCTAssertEqual(DrillScenePlayback.zoom(for: 0.50, reduceMotion: true), 1)
    }

    func testRendersKeyScenesWithoutBlankFrames() throws {
        let scenes: [(String, DrillAnimationSpec)] = [
            ("lowPoint", DrillAnimationSpec(scene: .lowPoint, caption: "towel", params: ["variant": "towel"])),
            ("startLine", DrillAnimationSpec(scene: .startLine, caption: "gate", params: ["variant": "gate"])),
            ("puttLag", DrillAnimationSpec(scene: .puttLag, caption: "ladder", params: ["variant": "ladder"])),
            ("landingSpot", DrillAnimationSpec(scene: .landingSpot, caption: "chip", params: ["variant": "towel"])),
            ("bunker", DrillAnimationSpec(scene: .bunkerEntry, caption: "line", params: ["variant": "line"])),
            ("tempo", DrillAnimationSpec(scene: .tempo, caption: "beats", params: ["variant": "beats"])),
            ("swingPath", DrillAnimationSpec(scene: .swingPath, caption: "cover", params: ["variant": "headcover"])),
            ("alignment", DrillAnimationSpec(scene: .alignment, caption: "rail", params: ["variant": "railroad"])),
        ]

        for (name, spec) in scenes {
            let correct = try render(spec: spec, mistake: false)
            let mistake = try render(spec: spec, mistake: true)
            XCTAssertGreaterThan(correct.pngData()?.count ?? 0, 2_000, name)
            XCTAssertNotEqual(correct.pngData(), mistake.pngData(), name)
            XCTAssertFalse(isNearlySolid(correct), name)
        }
    }

    func testDarkModeRenderDiffersFromLight() throws {
        let spec = DrillAnimationSpec(scene: .lowPoint, caption: "towel", params: ["variant": "towel"])
        let light = try render(spec: spec, mistake: false, scheme: .light)
        let dark = try render(spec: spec, mistake: false, scheme: .dark)
        XCTAssertNotEqual(light.pngData(), dark.pngData())
    }

    func testSixtyFramesStayWithinBudget() throws {
        let spec = DrillAnimationSpec(scene: .lowPoint, caption: "towel", params: ["variant": "towel"])
        let start = CFAbsoluteTimeGetCurrent()
        for frame in 0..<60 {
            _ = try render(spec: spec, mistake: false, progress: Double(frame) / 59.0)
        }
        let elapsed = CFAbsoluteTimeGetCurrent() - start
        XCTAssertLessThan(elapsed, 4.0, "60 scene renders took \(elapsed)s")
    }

    private func render(
        spec: DrillAnimationSpec,
        mistake: Bool,
        progress: Double = 0.52,
        scheme: ColorScheme = .light
    ) throws -> UIImage {
        let view = DrillSceneSnapshotView(spec: spec, mistake: mistake, progress: progress, scheme: scheme)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        return try XCTUnwrap(renderer.uiImage)
    }

    private func isNearlySolid(_ image: UIImage) -> Bool {
        guard let cgImage = image.cgImage else { return true }
        guard let data = cgImage.dataProvider?.data, let ptr = CFDataGetBytePtr(data) else { return true }
        let bpp = max(cgImage.bitsPerPixel / 8, 1)
        let first = (0..<bpp).map { ptr[$0] }
        var different = 0
        let stepX = max(cgImage.width / 16, 1)
        let stepY = max(cgImage.height / 16, 1)
        for y in stride(from: 0, to: cgImage.height, by: stepY) {
            for x in stride(from: 0, to: cgImage.width, by: stepX) {
                let offset = (y * cgImage.bytesPerRow) + (x * bpp)
                if (0..<bpp).contains(where: { ptr[offset + $0] != first[$0] }) {
                    different += 1
                }
            }
        }
        return different < 8
    }
}

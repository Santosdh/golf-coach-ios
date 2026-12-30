import GolfCore
import SwiftUI

struct DrillAnimationCard: View {
    let spec: DrillAnimationSpec
    @State private var showMistake = false
    @State private var isPlaying = true
    @State private var speed: Double = 1
    @State private var linearProgress: Double = 0
    @State private var lastTick: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Form", selection: $showMistake) {
                Text("Correct").tag(false)
                Text("Common mistake").tag(true)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("drill.animation.mode")

            DrillSceneCanvas(
                spec: spec,
                mistake: showMistake,
                progress: displayedProgress,
                reduceMotion: reduceMotion,
                palette: DrillScenePalette.current(colorScheme)
            )
            .frame(height: 348)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityIdentifier(showMistake ? "drill.animation.mistake" : "drill.animation.correct")

            playbackBar

            if !spec.caption.isEmpty {
                Text(spec.caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            if reduceMotion {
                isPlaying = false
                linearProgress = DrillScenePlayback.keyMoment
            }
        }
        .onChange(of: reduceMotion) { _, reduced in
            if reduced {
                isPlaying = false
                linearProgress = DrillScenePlayback.keyMoment
            }
        }
        .onChange(of: showMistake) { _, _ in
            linearProgress = 0
            lastTick = nil
            if !reduceMotion { isPlaying = true }
        }
    }

    private var displayedProgress: Double {
        if reduceMotion { return DrillScenePlayback.keyMoment }
        return DrillScenePlayback.sceneProgress(linear: linearProgress, autoSlowMo: speed == 1)
    }

    private var playbackBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button {
                    isPlaying.toggle()
                    lastTick = nil
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 36, height: 36)
                }
                .disabled(reduceMotion)
                .accessibilityIdentifier("drill.animation.play")
                .accessibilityLabel(isPlaying ? "Pause" : "Play")

                ForEach([0.25, 0.5, 1.0], id: \.self) { value in
                    Button(speedLabel(value)) {
                        speed = value
                    }
                    .font(.caption.weight(speed == value ? .bold : .regular))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(speed == value ? GolfTheme.fairway.opacity(0.18) : Color.clear, in: Capsule())
                    .accessibilityIdentifier("drill.animation.speed.\(speedLabel(value))")
                }
                Spacer()
            }

            Slider(value: $linearProgress, in: 0...1) { editing in
                if editing {
                    isPlaying = false
                    lastTick = nil
                }
            }
            .tint(GolfTheme.fairway)
            .disabled(reduceMotion)
            .accessibilityIdentifier("drill.animation.scrubber")
        }
        .background(playbackTicker)
    }

    private var playbackTicker: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isPlaying || reduceMotion)) { timeline in
            Color.clear
                .onChange(of: timeline.date) { _, date in
                    guard isPlaying, !reduceMotion else { return }
                    if let lastTick {
                        let delta = date.timeIntervalSince(lastTick) * speed / DrillScenePlayback.duration
                        linearProgress = (linearProgress + delta).truncatingRemainder(dividingBy: 1)
                    }
                    lastTick = date
                }
        }
        .frame(height: 0)
    }

    private func speedLabel(_ value: Double) -> String {
        if value == 1 { return "1x" }
        if value == 0.5 { return "0.5x" }
        return "0.25x"
    }
}

struct DrillSceneCanvas: View {
    let spec: DrillAnimationSpec
    let mistake: Bool
    let progress: Double
    let reduceMotion: Bool
    let palette: DrillScenePalette

    var body: some View {
        Canvas { context, size in
            var drawContext = context
            let zoom = DrillScenePlayback.zoom(for: progress, reduceMotion: reduceMotion)
            if zoom > 1.001 {
                let focus = DrillScenePlayback.keyFocus(for: spec, size: size)
                drawContext.translateBy(x: focus.x, y: focus.y)
                drawContext.scaleBy(x: zoom, y: zoom)
                drawContext.translateBy(x: -focus.x, y: -focus.y)
            }
            DrillScenePainter.draw(
                spec: spec,
                mistake: mistake,
                progress: progress,
                context: &drawContext,
                size: size,
                palette: palette,
                reduceMotion: reduceMotion
            )
        }
    }
}

struct DrillSceneSnapshotView: View {
    let spec: DrillAnimationSpec
    var mistake: Bool = false
    var progress: Double = 0.52
    var scheme: ColorScheme = .light

    var body: some View {
        DrillSceneCanvas(
            spec: spec,
            mistake: mistake,
            progress: progress,
            reduceMotion: true,
            palette: DrillScenePalette.current(scheme)
        )
        .frame(width: 360, height: 348)
        .environment(\.colorScheme, scheme)
    }
}

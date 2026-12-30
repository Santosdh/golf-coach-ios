import GolfCore
import SwiftData
import SwiftUI

struct RoundEntryView: View {
    let roundID: UUID

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var storedRounds: [RoundEntity]

    @State private var round: Round?
    @State private var holeIndex = 0
    @State private var girLocked = false
    @State private var showExtras = false
    @State private var showFinishConfirm = false

    init(roundID: UUID) {
        self.roundID = roundID
        _storedRounds = Query(filter: #Predicate<RoundEntity> { $0.id == roundID })
    }

    var body: some View {
        Group {
            if let round, holeIndex < round.holes.count {
                entryContent(round: round, hole: round.holes[holeIndex])
                    .id(round.holes[holeIndex].holeNumber)
            } else {
                ProgressView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: load)
        .onChange(of: storedRounds.count) { _, _ in
            if round == nil { load() }
        }
    }

    @ViewBuilder
    private func entryContent(round: Round, hole: HoleScore) -> some View {
        VStack(spacing: 0) {
            header(round: round, hole: hole)
            holeStrip(round: round)

            ScrollView {
                VStack(spacing: 12) {
                    stepperCard(
                        title: "Score",
                        value: hole.score,
                        accessibilityID: "entry.score",
                        range: 1...15
                    ) { newValue in
                        updateHole { hole in
                            hole.score = newValue
                            refreshSuggestedGIR(&hole)
                        }
                    }

                    stepperCard(
                        title: "Putts",
                        value: hole.putts,
                        accessibilityID: "entry.putts",
                        range: 0...6
                    ) { newValue in
                        updateHole { hole in
                            hole.putts = newValue
                            refreshSuggestedGIR(&hole)
                        }
                    }

                    if hole.par != 3 {
                        fairwayPicker(current: hole.fairway)
                    }

                    girPicker(current: hole.gir)

                    extras(hole: hole)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }

            footer(round: round)
        }
        .background(Color(.systemGroupedBackground))
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Hole \(hole.holeNumber)")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { persist(); dismiss() }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Finish") { showFinishConfirm = true }
                    .accessibilityIdentifier("entry.finish")
            }
        }
        .confirmationDialog("Finish this round?", isPresented: $showFinishConfirm, titleVisibility: .visible) {
            Button("Save completed round") { finish() }
            Button("Keep editing", role: .cancel) {}
        }
    }

    private func header(round: Round, hole: HoleScore) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(round.courseName)
                    .font(.headline)
                Text("Par \(hole.par) · \(round.teeName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatters.score(round.grossScore))
                    .font(.title.weight(.bold).monospacedDigit())
                Text(Formatters.vsPar(round.scoreVsPar))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func holeStrip(round: Round) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(round.holes.enumerated()), id: \.element.holeNumber) { index, hole in
                    Button {
                        persist()
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            holeIndex = index
                            girLocked = false
                        }
                    } label: {
                        Text("\(hole.holeNumber)")
                            .font(.subheadline.weight(.semibold))
                            .frame(width: 36, height: 36)
                            .background(index == holeIndex ? GolfTheme.fairway : Color(.tertiarySystemFill), in: Circle())
                            .foregroundStyle(index == holeIndex ? .white : .primary)
                    }
                    .accessibilityIdentifier("entry.hole.\(hole.holeNumber)")
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    private func stepperCard(
        title: String,
        value: Int,
        accessibilityID: String,
        range: ClosedRange<Int>,
        onChange: @escaping (Int) -> Void
    ) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
            HStack(spacing: 24) {
                stepButton(
                    systemImage: "minus",
                    identifier: "\(accessibilityID).minus",
                    enabled: value > range.lowerBound
                ) {
                    onChange(value - 1)
                }
                Text("\(value)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .frame(minWidth: 72)
                    .accessibilityIdentifier(accessibilityID)
                stepButton(
                    systemImage: "plus",
                    identifier: "\(accessibilityID).plus",
                    enabled: value < range.upperBound
                ) {
                    onChange(value + 1)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(GolfTheme.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func stepButton(systemImage: String, identifier: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title.weight(.bold))
                .frame(width: 60, height: 60)
                .background(GolfTheme.fairway.opacity(enabled ? 1 : 0.3), in: Circle())
                .foregroundStyle(.white)
        }
        .disabled(!enabled)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(systemImage == "plus" ? "Increase" : "Decrease")
    }

    private func fairwayPicker(current: FairwayResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Fairway")
                .font(.headline)
            HStack(spacing: 8) {
                ForEach([FairwayResult.hit, .left, .right, .short], id: \.self) { result in
                    Button {
                        updateHole { $0.fairway = result }
                    } label: {
                        Text(result.displayName)
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: GolfTheme.minTap)
                            .background(current == result ? GolfTheme.fairway : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .foregroundStyle(current == result ? .white : .primary)
                    }
                    .accessibilityIdentifier("entry.fairway.\(result.rawValue)")
                }
            }
        }
    }

    private func girPicker(current: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Green in regulation")
                .font(.headline)
            HStack(spacing: 8) {
                girButton(title: "GIR", selected: current, identifier: "entry.gir.yes") {
                    girLocked = true
                    updateHole { $0.gir = true }
                    autoAdvance()
                }
                girButton(title: "Missed", selected: !current, identifier: "entry.gir.no") {
                    girLocked = true
                    updateHole { $0.gir = false }
                    autoAdvance()
                }
            }
        }
    }

    private func girButton(title: String, selected: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(selected ? GolfTheme.fairway : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(selected ? .white : .primary)
        }
        .accessibilityIdentifier(identifier)
    }

    private func extras(hole: HoleScore) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                showExtras.toggle()
            } label: {
                HStack {
                    Text("Penalties, sand, first putt")
                    Spacer()
                    Image(systemName: showExtras ? "chevron.up" : "chevron.down")
                }
                .font(.headline)
                .frame(minHeight: GolfTheme.minTap)
            }
            .foregroundStyle(.primary)

            if showExtras {
                Stepper("Penalty strokes \(hole.penaltyStrokes)", value: Binding(
                    get: { hole.penaltyStrokes },
                    set: { newValue in updateHole { $0.penaltyStrokes = newValue } }
                ), in: 0...5)

                Stepper("Sand shots \(hole.sandShots)", value: Binding(
                    get: { hole.sandShots },
                    set: { newValue in updateHole { $0.sandShots = newValue } }
                ), in: 0...5)

                Stepper(
                    hole.firstPuttDistanceFeet.map { "First putt \($0) ft" } ?? "First putt distance",
                    value: Binding(
                        get: { hole.firstPuttDistanceFeet ?? 0 },
                        set: { newValue in updateHole { $0.firstPuttDistanceFeet = newValue == 0 ? nil : newValue } }
                    ),
                    in: 0...80
                )
            }
        }
        .padding(16)
        .background(GolfTheme.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func footer(round: Round) -> some View {
        HStack(spacing: 12) {
            Button {
                persist()
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    holeIndex = max(0, holeIndex - 1)
                    girLocked = false
                }
            } label: {
                Text("Previous")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.bordered)
            .disabled(holeIndex == 0)

            Button {
                persist()
                if holeIndex < round.holes.count - 1 {
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        holeIndex += 1
                        girLocked = false
                    }
                } else {
                    showFinishConfirm = true
                }
            } label: {
                Text(holeIndex == round.holes.count - 1 ? "Review" : "Next hole")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .tint(GolfTheme.fairway)
            .accessibilityIdentifier("entry.next")
        }
        .padding(16)
        .background(.bar)
    }

    private func load() {
        guard let entity = storedRounds.first else { return }
        round = GolfMapping.round(from: entity)
        if let firstUnfinished = round?.holes.firstIndex(where: { $0.score == $0.par && $0.putts == 2 && $0.gir }) {
            // Keep hole 1 as the start; resume at the first hole only if the round is fresh.
            if round?.status == .inProgress, round?.holes.allSatisfy({ $0.score == $0.par && $0.putts == 2 }) == true {
                holeIndex = 0
            } else if round?.status == .inProgress {
                holeIndex = min(firstUnfinished, (round?.holes.count ?? 1) - 1)
            }
        }
    }

    private func updateHole(_ mutate: (inout HoleScore) -> Void) {
        guard var current = round, current.holes.indices.contains(holeIndex) else { return }
        mutate(&current.holes[holeIndex])
        round = current
        persist()
    }

    private func refreshSuggestedGIR(_ hole: inout HoleScore) {
        guard !girLocked else { return }
        hole.gir = HoleScore.suggestedGIR(score: hole.score, putts: hole.putts, par: hole.par)
    }

    private func autoAdvance() {
        persist()
        guard let round else { return }
        if holeIndex < round.holes.count - 1 {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                holeIndex += 1
                girLocked = false
            }
        }
    }

    private func persist() {
        guard let round, let entity = storedRounds.first else { return }
        GolfMapping.apply(round, to: entity)
        try? modelContext.save()
    }

    private func finish() {
        guard var round else { return }
        round.status = .completed
        self.round = round
        persist()
        dismiss()
    }
}

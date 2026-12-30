import GolfCore
import SwiftData
import SwiftUI

struct DrillDetailView: View {
    let drill: Drill
    @Query private var storedResults: [DrillResultEntity]
    @State private var isLogging = false
    @Environment(\.openURL) private var openURL

    private var results: [DrillResult] {
        storedResults
            .map(PracticeMapping.result(from:))
            .filter { $0.drillID == drill.id }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            Section {
                Button {
                    isLogging = true
                } label: {
                    Text("Start this drill")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(GolfTheme.fairway)
                .accessibilityIdentifier("drill.start")
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }

            Section("What this drill trains") {
                DrillAnimationCard(spec: drill.resolvedAnimation)
            }

            if !drill.confirmation.isEmpty {
                Section("How to know you're doing it right") {
                    ForEach(drill.confirmation, id: \.self) { item in
                        Label(item, systemImage: "checkmark.circle")
                    }
                }
            }

            Section("Target") {
                Text(targetLabel)
                Text("Difficulty \(drill.difficulty)")
                Text(drill.reps)
            }
            Section("Setup") {
                ForEach(Array(drill.setup.enumerated()), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                }
            }
            Section("Success metric") {
                Text(drill.success)
            }

            if !drill.why.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Why it works") {
                    Text(drill.why)
                }
            }
            if !drill.keyFeels.isEmpty {
                Section("What it should feel like") {
                    ForEach(drill.keyFeels, id: \.self) { feel in
                        Text(feel)
                    }
                }
            }
            if !drill.commonMistakes.isEmpty {
                Section("Common mistakes") {
                    ForEach(drill.commonMistakes, id: \.self) { mistake in
                        Text(mistake)
                    }
                }
            }
            if !drill.easier.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Make it easier") {
                    Text(drill.easier)
                }
            }
            if !drill.harder.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Make it harder") {
                    Text(drill.harder)
                }
            }
            if let url = drill.demoURL {
                Section {
                    Button("Watch a demo") {
                        openURL(url)
                    }
                    .accessibilityIdentifier("drill.watchDemo")
                }
            }

            Section("Results") {
                if results.isEmpty {
                    Text("No logged results yet.")
                        .foregroundStyle(.secondary)
                } else {
                    if let rate = PracticeStats.successRate(results: results, drillID: drill.id) {
                        LabeledContent("Success rate", value: String(format: "%.0f%%", rate * 100))
                    }
                    ForEach(results) { result in
                        HStack {
                            Text(Formatters.roundDate.string(from: result.date))
                            Spacer()
                            Text("\(result.makes)/\(result.attempts)")
                            if result.hitSuccessMetric {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(GolfTheme.fairway)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(drill.name)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("drill.detail")
        .sheet(isPresented: $isLogging) {
            DrillSessionLoggerView(drill: drill)
        }
    }

    private var targetLabel: String {
        switch drill.drillTarget {
        case .stat(let key): return key.displayName
        case .fault(let name): return "Fault: \(name)"
        }
    }
}

struct DrillSessionLoggerView: View {
    let drill: Drill

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PracticeSessionEntity.date, order: .reverse) private var storedSessions: [PracticeSessionEntity]

    @State private var makes: Int
    @State private var attempts: Int
    @State private var notes = ""
    @State private var durationMinutes = 0
    @State private var timerRunning = false
    @State private var elapsedSeconds = 0

    init(drill: Drill) {
        self.drill = drill
        let prefill = DrillSessionLogger.prefilledScore(for: drill)
        _makes = State(initialValue: prefill.makes)
        _attempts = State(initialValue: prefill.attempts)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Result") {
                    Stepper("Made \(makes)", value: $makes, in: 0...max(attempts, 50))
                        .accessibilityIdentifier("drill.log.makes")
                    Stepper("Attempted \(attempts)", value: $attempts, in: 1...50)
                        .accessibilityIdentifier("drill.log.attempts")
                    Text("Success metric: \(drill.success)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Timer") {
                    Text(timerLabel)
                        .font(.title2.monospacedDigit())
                    HStack {
                        Button(timerRunning ? "Pause" : "Start timer") {
                            timerRunning.toggle()
                        }
                        Button("Reset") {
                            timerRunning = false
                            elapsedSeconds = 0
                            durationMinutes = 0
                        }
                    }
                    Stepper(durationMinutes == 0 ? "Duration optional" : "Duration \(durationMinutes) min", value: $durationMinutes, in: 0...240)
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle(drill.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .accessibilityIdentifier("drill.log.save")
                }
            }
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
                guard timerRunning else { return }
                elapsedSeconds += 1
                durationMinutes = max(durationMinutes, Int(ceil(Double(elapsedSeconds) / 60.0)))
            }
        }
    }

    private var timerLabel: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func save() {
        let location = DrillSessionLogger.lastUsedLocation(
            from: storedSessions.map(PracticeMapping.session(from:))
        )
        let entry = DrillSessionLogger.log(
            drill: drill,
            makes: makes,
            attempts: attempts,
            notes: notes,
            location: location,
            durationMinutes: durationMinutes > 0 ? durationMinutes : nil
        )
        modelContext.insert(PracticeMapping.entity(from: entry.session))
        modelContext.insert(
            DrillResultEntity(
                id: entry.result.id,
                drillID: entry.result.drillID,
                sessionID: entry.result.sessionID,
                date: entry.result.date,
                makes: entry.result.makes,
                attempts: entry.result.attempts,
                hitSuccessMetric: entry.result.hitSuccessMetric
            )
        )
        try? modelContext.save()
        dismiss()
    }
}

import GolfCore
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settingsRows: [GolferSettingsEntity]

    private var settings: GolferSettingsEntity {
        settingsRows.first ?? SettingsStore.current(in: modelContext)
    }

    var body: some View {
        Form {
            Section("Target") {
                Picker("Typical band", selection: Binding(
                    get: { settings.targetBand },
                    set: { settings.targetBand = $0; try? modelContext.save() }
                )) {
                    ForEach(CoachingCatalog.benchmarks.benchmarks) { band in
                        Text(band.band == 0 ? "Scratch" : "\(band.band)").tag(band.band)
                    }
                }
                Text("Default target is the 15–20 range. The app starts on the typical 15 band.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Picker("Gap window", selection: Binding(
                    get: { settings.statsWindow },
                    set: { settings.statsWindow = $0; try? modelContext.save() }
                )) {
                    Text("Last 5").tag(5)
                    Text("Last 10").tag(10)
                    Text("Last 20").tag(20)
                }
            }

            Section("Typical benchmarks") {
                Text("Typical values are coaching estimates of amateur averages, not tied to one dataset. You can edit them.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                NavigationLink("Edit typical values") {
                    BenchmarkEditorView()
                }
            }
        }
        .navigationTitle("Settings")
        .onAppear {
            _ = SettingsStore.current(in: modelContext)
        }
    }
}

struct BenchmarkEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settingsRows: [GolferSettingsEntity]
    @State private var selectedBand = 15
    @State private var draft = TypicalBenchmark(
        band: 15,
        scoringAvg: 87,
        fairwaysPct: 46,
        girPct: 28,
        puttsPerRound: 32.5,
        threePuttRate: 9,
        upAndDownPct: 27,
        sandSavePct: 22,
        penaltiesPerRound: 1.4
    )

    private var settings: GolferSettingsEntity {
        settingsRows.first ?? SettingsStore.current(in: modelContext)
    }

    private var table: BenchmarkTable {
        CoachingCatalog.table(using: settings)
    }

    var body: some View {
        Form {
            Picker("Band", selection: $selectedBand) {
                ForEach(table.benchmarks) { band in
                    Text(band.displayName).tag(band.band)
                }
            }
            .onChange(of: selectedBand) { _, newValue in
                load(band: newValue)
            }

            Section("Typical values") {
                ForEach(StatKey.benchmarkStats, id: \.self) { stat in
                    HStack {
                        Text(stat.displayName)
                        Spacer()
                        TextField(
                            stat.displayName,
                            value: Binding(
                                get: { draft.value(for: stat) ?? 0 },
                                set: { draft.setValue($0, for: stat) }
                            ),
                            format: .number
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    }
                }
            }

            Button("Save typical values") { save() }
            Button("Reset to shipped typical values", role: .destructive) { reset() }
        }
        .navigationTitle("Typical benchmarks")
        .onAppear { load(band: selectedBand) }
    }

    private func load(band: Int) {
        if let value = table.band(band) {
            draft = value
        }
    }

    private func save() {
        var overrides = SettingsStore.overrides(from: settings)
        overrides.removeAll { $0.band == draft.band }
        overrides.append(draft)
        SettingsStore.saveOverrides(overrides, to: settings)
        try? modelContext.save()
    }

    private func reset() {
        SettingsStore.saveOverrides([], to: settings)
        try? modelContext.save()
        load(band: selectedBand)
    }
}

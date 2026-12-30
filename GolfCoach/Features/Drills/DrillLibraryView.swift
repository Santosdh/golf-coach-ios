import GolfCore
import SwiftData
import SwiftUI

struct DrillLibraryView: View {
    @Query private var storedResults: [DrillResultEntity]
    @State private var filter: DrillFilter = .all

    private var drills: [Drill] {
        switch filter {
        case .all:
            return CoachingCatalog.drills.drills
        case .stats:
            return CoachingCatalog.drills.drills.filter { !$0.isFaultDrill }
        case .faults:
            return CoachingCatalog.drills.faultDrills
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Filter", selection: $filter) {
                        ForEach(DrillFilter.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text("Fault drills stay in the library for later video fault detection. They are not mapped to stats yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                ForEach(drills) { drill in
                    NavigationLink {
                        DrillDetailView(drill: drill)
                    } label: {
                        DrillRow(
                            drill: drill,
                            successRate: PracticeStats.successRate(
                                results: storedResults.map(PracticeMapping.result(from:)),
                                drillID: drill.id
                            )
                        )
                    }
                }
            }
            .navigationTitle("Drills")
            .safeAreaPadding(.bottom, 88)
            .accessibilityIdentifier("drills.list")
        }
    }
}

private struct DrillRow: View {
    let drill: Drill
    let successRate: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(drill.name)
                .font(.headline)
            Text("\(drill.category.capitalized) · difficulty \(drill.difficulty) · \(targetLabel)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let successRate {
                Text(String(format: "Success rate %.0f%%", successRate * 100))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private var targetLabel: String {
        switch drill.drillTarget {
        case .stat(let key): return key.displayName
        case .fault(let name): return "Fault: \(name)"
        }
    }
}

struct DrillDetailView: View {
    let drill: Drill
    @Query private var storedResults: [DrillResultEntity]

    private var results: [DrillResult] {
        storedResults
            .map(PracticeMapping.result(from:))
            .filter { $0.drillID == drill.id }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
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
    }

    private var targetLabel: String {
        switch drill.drillTarget {
        case .stat(let key): return key.displayName
        case .fault(let name): return "Fault: \(name)"
        }
    }
}

private enum DrillFilter: String, CaseIterable, Identifiable {
    case all, stats, faults
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "All"
        case .stats: return "Stats"
        case .faults: return "Faults"
        }
    }
}

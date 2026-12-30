import SwiftUI

enum GolfTheme {
    static let fairway = Color(red: 0.13, green: 0.45, blue: 0.27)
    static let sand = Color(red: 0.76, green: 0.62, blue: 0.35)
    static let flag = Color(red: 0.75, green: 0.18, blue: 0.18)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let minTap: CGFloat = 52
}

enum Formatters {
    static func score(_ value: Int) -> String {
        "\(value)"
    }

    static func vsPar(_ value: Int) -> String {
        if value == 0 { return "E" }
        return value > 0 ? "+\(value)" : "\(value)"
    }

    static func vsPar(_ value: Double) -> String {
        if abs(value) < 0.05 { return "E" }
        return String(format: value > 0 ? "+%.1f" : "%.1f", value)
    }

    static func oneDecimal(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.1f", value)
    }

    static func percent(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.0f%%", value)
    }

    static func index(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.1f", value)
    }

    static let roundDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

struct StatCard: View {
    let title: String
    let value: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
            if let subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(GolfTheme.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text(message))
    }
}

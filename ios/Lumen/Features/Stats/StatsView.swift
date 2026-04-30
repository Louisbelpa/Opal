import SwiftUI
import Charts
import SwiftData

struct StatsView: View {
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Color.surfaceBase.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        Card {
                            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                                Text("Cette semaine")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                Chart(weeklyData(), id: \.day) { item in
                                    BarMark(
                                        x: .value("Jour", item.day),
                                        y: .value("Minutes", item.minutes)
                                    )
                                    .foregroundStyle(Theme.Color.dawn)
                                    .cornerRadius(6)
                                }
                                .frame(height: 180)
                            }
                        }
                        Card {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                Text("Total focus")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(Theme.Color.textSecondary)
                                Text(formatTotal())
                                    .font(Theme.Font.displayL)
                                    .foregroundStyle(Theme.Color.textPrimary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(Theme.Spacing.lg)
                }
            }
            .navigationTitle("Stats")
        }
    }

    private struct DayData { let day: String; let minutes: Int }

    private func weeklyData() -> [DayData] {
        let cal = Calendar.current
        let labels = ["L", "M", "M", "J", "V", "S", "D"]
        let now = Date()
        return (0..<7).map { offset in
            guard let day = cal.date(byAdding: .day, value: offset - 6, to: now) else {
                return DayData(day: labels[offset], minutes: 0)
            }
            let total = sessions
                .filter { cal.isDate($0.startedAt, inSameDayAs: day) }
                .reduce(0) { $0 + Int($1.actualDuration / 60) }
            return DayData(day: labels[offset], minutes: total)
        }
    }

    private func formatTotal() -> String {
        let total = sessions.reduce(0) { $0 + $1.actualDuration }
        let hours = Int(total) / 3600
        let minutes = (Int(total) % 3600) / 60
        return "\(hours)h \(minutes)"
    }
}

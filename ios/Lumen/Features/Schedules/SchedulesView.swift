import SwiftUI
import SwiftData

struct SchedulesView: View {
    @Query private var schedules: [Schedule]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Color.surfaceBase.ignoresSafeArea()
                if schedules.isEmpty {
                    EmptyState(
                        symbol: "calendar.badge.plus",
                        title: "Aucune plage pour le moment.",
                        subtitle: "Crée une plage récurrente pour bloquer automatiquement les distractions."
                    )
                } else {
                    List(schedules) { s in
                        VStack(alignment: .leading) {
                            Text(s.name).font(Theme.Font.titleM)
                            Text(humanRange(s)).font(Theme.Font.caption).foregroundStyle(Theme.Color.textSecondary)
                        }
                    }
                }
            }
            .navigationTitle("Plages")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: { Image(systemName: "plus") }
                }
            }
        }
    }

    private func humanRange(_ s: Schedule) -> String {
        let start = String(format: "%02d:%02d", s.startMinute / 60, s.startMinute % 60)
        let end = String(format: "%02d:%02d", s.endMinute / 60, s.endMinute % 60)
        return "\(start) → \(end)"
    }
}

struct EmptyState: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: symbol)
                .font(.system(size: 48))
                .foregroundStyle(Theme.Color.dawn)
            Text(title)
                .font(Theme.Font.titleM)
                .foregroundStyle(Theme.Color.textPrimary)
            Text(subtitle)
                .font(Theme.Font.bodyM)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.Color.textSecondary)
                .padding(.horizontal, Theme.Spacing.xl)
        }
    }
}

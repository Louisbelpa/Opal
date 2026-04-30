import SwiftUI
import Charts
import SwiftData

struct StatsView: View {
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]
    @Query private var profiles: [UserProfile]
    var onStartFocus: (() -> Void)?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Color.surfaceBase.ignoresSafeArea()
                if sessions.isEmpty {
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.Color.dawn)
                        Text("Aucune donnée de focus")
                            .font(Theme.Font.titleM)
                            .foregroundStyle(Theme.Color.textPrimary)
                        Text("Démarre une première session pour voir tes progrès ici.")
                            .font(Theme.Font.bodyM)
                            .foregroundStyle(Theme.Color.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.xl)
                        PrimaryButton(title: "Aller à Focus", icon: "play.fill") {
                            onStartFocus?()
                        }
                        .padding(.horizontal, Theme.Spacing.lg)
                    }
                } else {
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
                                    Text("Temps total de focus")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                    Text(formatTotal())
                                        .font(Theme.Font.displayL)
                                        .foregroundStyle(Theme.Color.textPrimary)
                                    Text("Gemmes : \(profileGems) • Série : \(profileStreak)")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Card {
                                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                    Text("Tendance")
                                        .font(Theme.Font.titleM)
                                    Text(bestDayInsight)
                                        .font(Theme.Font.bodyM)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                    Text("Conseil : planifie une plage récurrente sur ton meilleur créneau.")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Card {
                                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                    Text("Historique récent")
                                        .font(Theme.Font.titleM)
                                    ForEach(sessions.prefix(8)) { session in
                                        HStack {
                                            Text(statusLabel(session.status))
                                            Spacer()
                                            Text(SessionStore.formatted(session.actualDuration))
                                                .monospacedDigit()
                                        }
                                        .font(Theme.Font.caption)
                                    }
                                }
                            }
                        }
                        .padding(Theme.Spacing.lg)
                    }
                }
            }
            .navigationTitle("Progrès")
        }
    }

    private struct DayData { let day: String; let minutes: Int }

    private func weeklyData() -> [DayData] {
        let cal = Calendar.current
        let labels = ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"]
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

    private var profileGems: Int { profiles.first?.gems ?? 0 }
    private var profileStreak: Int { profiles.first?.currentStreak ?? 0 }

    private var bestDayInsight: String {
        let data = weeklyData()
        guard let best = data.max(by: { $0.minutes < $1.minutes }), best.minutes > 0 else {
            return "Pas encore assez de données cette semaine."
        }
        return "Ton meilleur jour est \(best.day) avec \(best.minutes) min de focus."
    }

    private func statusLabel(_ raw: String) -> String {
        switch raw {
        case FocusSessionStatus.completed.rawValue: return "Terminée"
        case FocusSessionStatus.cancelled.rawValue: return "Annulée"
        case FocusSessionStatus.interrupted.rawValue: return "Interrompue"
        default: return "En cours"
        }
    }
}

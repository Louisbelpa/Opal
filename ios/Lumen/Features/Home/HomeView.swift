import SwiftUI

struct HomeView: View {
    @Environment(SessionStore.self) private var session
    @Environment(GamificationService.self) private var gamification
    @State private var showSessionSheet = false
    @State private var showActiveSession = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Color.surfaceBase.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Theme.Spacing.xl) {
                        header
                        Card {
                            VStack(spacing: Theme.Spacing.md) {
                                Image(systemName: "moon.stars.fill")
                                    .font(.system(size: 44))
                                    .foregroundStyle(Theme.Color.dawn)
                                Text("Quick Session")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                Text("Bloque les distractions pour le temps que tu choisis.")
                                    .font(Theme.Font.bodyM)
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(Theme.Color.textSecondary)
                                PrimaryButton(title: "Démarrer", icon: "play.fill") {
                                    showSessionSheet = true
                                }
                            }
                        }
                        Card {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                Text("Aujourd'hui")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                HStack {
                                    statTile(value: "\(gamification.currentStreak)", label: "Streak")
                                    statTile(value: "\(gamification.gems)", label: "Gems")
                                    statTile(value: "0", label: "Sessions")
                                }
                            }
                        }
                    }
                    .padding(Theme.Spacing.lg)
                }
            }
            .navigationTitle("Lumen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GemBadge(amount: gamification.gems)
                }
            }
            .sheet(isPresented: $showSessionSheet) {
                StartSessionSheet { duration, strict in
                    showSessionSheet = false
                    session.start(duration: duration, blocklistID: UUID(), strict: strict)
                    showActiveSession = true
                }
                .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $showActiveSession) {
                ActiveSessionView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Bonjour")
                .font(Theme.Font.bodyM)
                .foregroundStyle(Theme.Color.textSecondary)
            Text("Prêt à reprendre ton focus ?")
                .font(Theme.Font.displayL)
                .foregroundStyle(Theme.Color.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func statTile(value: String, label: String) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(value)
                .font(Theme.Font.titleM)
                .monospacedDigit()
                .foregroundStyle(Theme.Color.textPrimary)
            Text(label)
                .font(Theme.Font.caption)
                .foregroundStyle(Theme.Color.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Color.surfaceBase)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}

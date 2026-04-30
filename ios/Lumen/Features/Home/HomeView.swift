import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(SessionStore.self) private var sessionStore
    @Environment(SessionOrchestrator.self) private var orchestrator
    @Environment(BlockingService.self) private var blocking
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]
    @Query private var profiles: [UserProfile]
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
                                Text("Action rapide")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                Text("Démarre maintenant une session pour bloquer les distractions.")
                                    .font(Theme.Font.bodyM)
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(Theme.Color.textSecondary)
                                PrimaryButton(title: "Démarrer une session", icon: "play.fill") {
                                    showSessionSheet = true
                                }
                                Text(permissionStatusText)
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(permissionStatusColor)
                                    .multilineTextAlignment(.center)
                                if blocking.authState != .authorized {
                                    Text("Va dans Réglages pour activer Family Controls, puis relance une session.")
                                        .font(Theme.Font.caption)
                                        .foregroundStyle(Theme.Color.textSecondary)
                                        .multilineTextAlignment(.center)
                                }
                            }
                        }
                        Card {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                Text("Aujourd'hui")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                HStack {
                                    statTile(value: "\(streakValue)", label: "Série")
                                    statTile(value: "\(gemsValue)", label: "Gemmes")
                                    statTile(value: "\(todaySessions)", label: "Sessions")
                                }
                            }
                        }
                        Card {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                Text("État système")
                                    .font(Theme.Font.titleM)
                                    .foregroundStyle(Theme.Color.textPrimary)
                                Label(permissionStatusText, systemImage: blocking.authState == .authorized ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(permissionStatusColor)
                                Text("Blocklists: \(blocklistCount) • Limites actives: \(activeLimitCount)")
                                    .font(Theme.Font.caption)
                                    .foregroundStyle(Theme.Color.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if let error = orchestrator.lastError {
                            Text(error)
                                .font(Theme.Font.caption)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(Theme.Spacing.lg)
                }
            }
            .navigationTitle("Lumen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    GemBadge(amount: gemsValue)
                }
            }
            .sheet(isPresented: $showSessionSheet) {
                StartSessionSheet { duration, strict, blocklistID in
                    showSessionSheet = false
                    if let blocklist = fetchBlocklist(blocklistID) {
                        let started = orchestrator.startSession(
                            duration: duration,
                            strict: strict,
                            blocklist: blocklist,
                            context: modelContext
                        )
                        showActiveSession = started
                    }
                }
                .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $showActiveSession) {
                ActiveSessionView()
            }
            .onChange(of: sessionStore.active?.id) { _, newValue in
                if newValue == nil {
                    showActiveSession = false
                }
            }
            .onAppear {
                blocking.refreshAuthorizationStatus()
                orchestrator.recoverIfNeeded(context: modelContext)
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

    private var gemsValue: Int {
        sessions.reduce(0) { $0 + $1.gemsEarned }
    }

    private var streakValue: Int {
        profiles.first?.currentStreak ?? 0
    }

    private var todaySessions: Int {
        sessions.filter { Calendar.current.isDateInToday($0.startedAt) }.count
    }

    private var blocklistCount: Int {
        (try? modelContext.fetch(FetchDescriptor<Blocklist>()).count) ?? 0
    }

    private var activeLimitCount: Int {
        ((try? modelContext.fetch(FetchDescriptor<DailyLimitRule>())) ?? []).filter(\.isEnabled).count
    }

    private func fetchBlocklist(_ id: UUID) -> Blocklist? {
        let descriptor = FetchDescriptor<Blocklist>()
        return try? modelContext.fetch(descriptor).first(where: { $0.id == id })
    }

    private var permissionStatusText: String {
        switch blocking.authState {
        case .authorized:
            return "Family Controls actif. Le blocage est prêt."
        case .denied:
            return "Autorisation refusée. Active-la dans Réglages iOS."
        case .unknown:
            return "Autorisation non demandée. Active-la depuis l'onboarding ou Réglages."
        }
    }

    private var permissionStatusColor: Color {
        switch blocking.authState {
        case .authorized:
            return Theme.Color.success
        case .denied:
            return .red
        case .unknown:
            return Theme.Color.textSecondary
        }
    }
}

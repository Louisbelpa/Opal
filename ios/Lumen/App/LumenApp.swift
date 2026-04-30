import SwiftUI
import SwiftData
import FamilyControls

@main
struct LumenApp: App {
    @State private var sessionStore = SessionStore()
    @State private var blocking = BlockingService()
    @State private var gamification = GamificationService()
    @State private var orchestrator: SessionOrchestrator
    @State private var hasOnboarded = UserDefaults.standard.bool(forKey: "hasOnboarded")

    init() {
        let sessionStore = SessionStore()
        let blocking = BlockingService()
        let gamification = GamificationService()
        _sessionStore = State(initialValue: sessionStore)
        _blocking = State(initialValue: blocking)
        _gamification = State(initialValue: gamification)
        _orchestrator = State(initialValue: SessionOrchestrator(
            sessionStore: sessionStore,
            blockingService: blocking,
            gamificationService: gamification
        ))
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(hasOnboarded: $hasOnboarded)
                .environment(sessionStore)
                .environment(blocking)
                .environment(gamification)
                .environment(orchestrator)
                .tint(Theme.Color.accentPrimary)
                .task {
                    blocking.refreshAuthorizationStatus()
                }
        }
        .modelContainer(for: [
            FocusSession.self,
            Blocklist.self,
            Schedule.self,
            UserProfile.self,
            DailyLimitRule.self,
            DailyLimitUsage.self,
            SessionEvent.self
        ])
    }
}

private struct AppRootView: View {
    @Binding var hasOnboarded: Bool
    @Environment(\.modelContext) private var modelContext
    @Environment(GamificationService.self) private var gamification
    @Environment(SessionOrchestrator.self) private var orchestrator

    var body: some View {
        Group {
            if hasOnboarded {
                RootTabView()
            } else {
                OnboardingFlow(onFinish: { hasOnboarded = true })
            }
        }
        .task {
            bootstrapIfNeeded()
            orchestrator.recoverIfNeeded(context: modelContext)
        }
    }

    private func bootstrapIfNeeded() {
        if (try? modelContext.fetch(FetchDescriptor<UserProfile>()).isEmpty) == true {
            modelContext.insert(UserProfile())
        }
        if (try? modelContext.fetch(FetchDescriptor<Blocklist>()).isEmpty) == true {
            modelContext.insert(Blocklist(name: "Travail", icon: "briefcase.fill"))
        }
        try? modelContext.save()
        if let profile = try? modelContext.fetch(FetchDescriptor<UserProfile>()).first {
            gamification.sync(from: profile)
        }
    }
}

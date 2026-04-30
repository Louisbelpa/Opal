import SwiftUI
import SwiftData
import FamilyControls

@main
struct LumenApp: App {
    @State private var sessionStore = SessionStore()
    @State private var blocking = BlockingService()
    @State private var gamification = GamificationService()
    @State private var hasOnboarded = UserDefaults.standard.bool(forKey: "hasOnboarded")

    var body: some Scene {
        WindowGroup {
            Group {
                if hasOnboarded {
                    RootTabView()
                } else {
                    OnboardingFlow(onFinish: { hasOnboarded = true })
                }
            }
            .environment(sessionStore)
            .environment(blocking)
            .environment(gamification)
            .tint(Theme.Color.accentPrimary)
            .task {
                await blocking.requestAuthorizationIfNeeded()
            }
        }
        .modelContainer(for: [
            FocusSession.self,
            Blocklist.self,
            Schedule.self,
            UserProfile.self
        ])
    }
}

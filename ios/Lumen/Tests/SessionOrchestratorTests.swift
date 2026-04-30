import Foundation
import SwiftData
import Testing
@testable import Lumen

@Suite("SessionOrchestrator")
struct SessionOrchestratorTests {
    @MainActor
    @Test("recover finalizes expired running session without in-memory active")
    func recoverFinalizesExpiredSessionFromPersistenceOnly() throws {
        let (context, _) = try makeInMemoryContext()
        let sessionID = UUID()
        let blocklistID = UUID()
        let startedAt = Date().addingTimeInterval(-300)
        let session = FocusSession(
            id: sessionID,
            startedAt: startedAt,
            plannedDuration: 120,
            actualDuration: 0,
            endedAt: nil,
            wasStrict: false,
            blocklistID: blocklistID,
            gemsEarned: 0,
            status: FocusSessionStatus.running.rawValue
        )
        context.insert(session)
        try context.save()

        let sessionStore = SessionStore()
        let orchestrator = SessionOrchestrator(
            sessionStore: sessionStore,
            blockingService: BlockingService(),
            gamificationService: GamificationService()
        )

        orchestrator.recoverIfNeeded(context: context)

        let sessions = try context.fetch(FetchDescriptor<FocusSession>())
        let recovered = try #require(sessions.first(where: { $0.id == sessionID }))
        #expect(recovered.status == FocusSessionStatus.interrupted.rawValue)
        #expect(recovered.endedAt != nil)
        #expect(recovered.gemsEarned > 0)
        #expect(sessionStore.active == nil)
    }

    @MainActor
    @Test("finalization ignores already terminal session to prevent double reward")
    func finalizationIsIdempotentForAlreadyTerminalSession() throws {
        let (context, _) = try makeInMemoryContext()
        let sessionID = UUID()
        let blocklistID = UUID()
        let initialEndedAt = Date().addingTimeInterval(-30)
        let session = FocusSession(
            id: sessionID,
            startedAt: Date().addingTimeInterval(-300),
            plannedDuration: 120,
            actualDuration: 120,
            endedAt: initialEndedAt,
            wasStrict: false,
            blocklistID: blocklistID,
            gemsEarned: 5,
            status: FocusSessionStatus.completed.rawValue
        )
        context.insert(session)
        try context.save()

        let sessionStore = SessionStore()
        sessionStore.start(
            id: sessionID,
            startedAt: session.startedAt,
            duration: session.plannedDuration,
            blocklistID: blocklistID,
            strict: false
        )

        let orchestrator = SessionOrchestrator(
            sessionStore: sessionStore,
            blockingService: BlockingService(),
            gamificationService: GamificationService()
        )
        orchestrator.stopSessionByUser(context: context)

        let sessions = try context.fetch(FetchDescriptor<FocusSession>())
        let unchanged = try #require(sessions.first(where: { $0.id == sessionID }))
        #expect(unchanged.status == FocusSessionStatus.completed.rawValue)
        #expect(unchanged.gemsEarned == 5)
        #expect(unchanged.endedAt == initialEndedAt)

        let events = try context.fetch(FetchDescriptor<SessionEvent>())
        #expect(events.isEmpty)
    }

    @MainActor
    private func makeInMemoryContext() throws -> (ModelContext, ModelContainer) {
        let schema = Schema([
            FocusSession.self,
            Blocklist.self,
            Schedule.self,
            UserProfile.self,
            DailyLimitRule.self,
            DailyLimitUsage.self,
            SessionEvent.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        return (ModelContext(container), container)
    }
}

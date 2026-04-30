import Foundation
import SwiftData
import FamilyControls
import Observation

@Observable
@MainActor
final class SessionOrchestrator {
    private static let appGroup = "group.com.yourorg.lumen"
    private static let runningSessionIDKey = "running.session.id"
    private static let strictExitDelay: TimeInterval = 8
    private static let strictExitCooldown: TimeInterval = 20

    private let sessionStore: SessionStore
    private let blockingService: BlockingService
    private let gamificationService: GamificationService
    private let dailyLimitEngine = DailyLimitEngine()

    var lastError: String?
    var strictExitCooldownUntil: Date?
    var strictExitArmedUntil: Date?
    private var strictExitPendingSessionID: UUID?

    init(sessionStore: SessionStore, blockingService: BlockingService, gamificationService: GamificationService) {
        self.sessionStore = sessionStore
        self.blockingService = blockingService
        self.gamificationService = gamificationService
    }

    func startSession(
        duration: TimeInterval,
        strict: Bool,
        blocklist: Blocklist,
        context: ModelContext
    ) -> Bool {
        do {
            let selection = try decodeSelection(data: blocklist.familyTokensData)
            let allowedDuration = try dailyLimitEngine.allowedDuration(requested: duration, for: blocklist.id, context: context)
            guard allowedDuration > 0 else {
                lastError = "Limite quotidienne atteinte pour cette blocklist."
                return false
            }

            // Apply blocking first so we never persist a "running" session
            // when Family Controls authorization is missing.
            try blockingService.startSession(selection: selection, duration: allowedDuration)

            let session = FocusSession(
                startedAt: .now,
                plannedDuration: allowedDuration,
                actualDuration: 0,
                endedAt: nil,
                wasStrict: strict,
                blocklistID: blocklist.id,
                gemsEarned: 0,
                status: FocusSessionStatus.running.rawValue
            )
            context.insert(session)
            do {
                try context.save()
            } catch {
                blockingService.stopSession()
                throw error
            }

            sessionStore.start(
                id: session.id,
                startedAt: session.startedAt,
                duration: allowedDuration,
                blocklistID: blocklist.id,
                strict: strict
            )
            saveRunningSessionID(session.id)
            try logEvent(type: "started", sessionID: session.id, context: context)
            lastError = nil
            return true
        } catch {
            lastError = "Impossible de démarrer la session: \(error.localizedDescription)"
            return false
        }
    }

    func stopSessionByUser(context: ModelContext) {
        guard let active = sessionStore.active else { return }
        if active.isStrict {
            lastError = "Mode strict: utilise le parcours de sortie sécurisé."
            return
        }
        finalizeSession(status: .cancelled, context: context)
    }

    func beginStrictExitFlow(context: ModelContext) {
        guard let active = sessionStore.active, active.isStrict else { return }
        if let cooldown = strictExitCooldownUntil, cooldown > .now {
            let remaining = Int(cooldown.timeIntervalSinceNow.rounded(.up))
            lastError = "Sortie temporairement bloquée (\(max(remaining, 1))s)."
            return
        }
        strictExitPendingSessionID = active.id
        strictExitArmedUntil = Date().addingTimeInterval(Self.strictExitDelay)
        try? logEvent(type: "strict_exit_requested", sessionID: active.id, context: context)
        try? context.save()
        lastError = "Confirme après le délai de sécurité."
    }

    func cancelStrictExitFlow(context: ModelContext) {
        if let pending = strictExitPendingSessionID {
            try? logEvent(type: "strict_exit_cancelled", sessionID: pending, context: context)
            try? context.save()
        }
        strictExitPendingSessionID = nil
        strictExitArmedUntil = nil
    }

    func confirmStrictExit(context: ModelContext) -> Bool {
        guard let active = sessionStore.active, active.isStrict else { return false }
        guard strictExitPendingSessionID == active.id else {
            lastError = "Commence d'abord la sortie sécurisée."
            return false
        }
        if let armedUntil = strictExitArmedUntil, .now < armedUntil {
            let remaining = Int(armedUntil.timeIntervalSinceNow.rounded(.up))
            lastError = "Patiente encore \(max(remaining, 1))s avant confirmation."
            return false
        }
        strictExitCooldownUntil = Date().addingTimeInterval(Self.strictExitCooldown)
        try? logEvent(type: "strict_exit_confirmed", sessionID: active.id, context: context)
        try? context.save()
        finalizeSession(status: .cancelled, context: context)
        return true
    }

    func tick(context: ModelContext) {
        guard sessionStore.active != nil else { return }
        if sessionStore.remaining <= 0.5 {
            finalizeSession(status: .completed, context: context)
        }
        reconcileWithExtension(context: context)
    }

    func recoverIfNeeded(context: ModelContext) {
        do {
            let sessions = try context.fetch(FetchDescriptor<FocusSession>())
                .filter { $0.status == FocusSessionStatus.running.rawValue }
            guard let running = sessions.sorted(by: { $0.startedAt > $1.startedAt }).first else { return }

            let remaining = running.startedAt.addingTimeInterval(running.plannedDuration).timeIntervalSinceNow
            if remaining <= 0 {
                finalizeSession(status: .interrupted, context: context)
                return
            }
            sessionStore.start(
                id: running.id,
                startedAt: running.startedAt,
                duration: running.plannedDuration,
                blocklistID: running.blocklistID,
                strict: running.wasStrict
            )
            saveRunningSessionID(running.id)
        } catch {
            lastError = "Erreur de reprise: \(error.localizedDescription)"
        }
    }

    private func finalizeSession(status: FocusSessionStatus, context: ModelContext) {
        do {
            guard let record = try resolveFinalizableSession(context: context) else { return }
            guard record.status == FocusSessionStatus.running.rawValue else {
                // Already finalized: cleanup transient in-memory state only.
                sessionStore.complete()
                clearRunningSessionID()
                lastError = nil
                return
            }

            let actual = actualDuration(for: record)
            record.actualDuration = actual
            record.endedAt = .now
            record.status = status.rawValue

            let earned = gamificationService.reward(forDuration: actual, strict: record.wasStrict)
            record.gemsEarned = earned
            try updateProfile(context: context)
            if !record.didRecordConsumption {
                try dailyLimitEngine.recordConsumption(duration: actual, for: record.blocklistID, context: context)
                record.didRecordConsumption = true
            }
            try logEvent(type: status.rawValue, sessionID: record.id, context: context)
            try context.save()

            blockingService.stopSession()
            sessionStore.complete()
            clearRunningSessionID()
            strictExitPendingSessionID = nil
            strictExitArmedUntil = nil
            lastError = nil
        } catch {
            lastError = "Erreur de fin de session: \(error.localizedDescription)"
        }
    }

    private func updateProfile(context: ModelContext) throws {
        let profiles = try context.fetch(FetchDescriptor<UserProfile>())
        let profile = profiles.first ?? {
            let user = UserProfile()
            context.insert(user)
            return user
        }()
        profile.gems = gamificationService.gems
        profile.currentStreak = gamificationService.currentStreak
        profile.longestStreak = gamificationService.longestStreak
        profile.lastSessionDate = .now
    }

    private func decodeSelection(data: Data) throws -> FamilyActivitySelection {
        guard !data.isEmpty else {
            throw NSError(domain: "Lumen", code: 1, userInfo: [NSLocalizedDescriptionKey: "Blocklist vide. Ajoute au moins une app/site."])
        }
        return try JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    private func logEvent(type: String, sessionID: UUID, context: ModelContext) throws {
        context.insert(SessionEvent(sessionID: sessionID, type: type))
    }

    private func reconcileWithExtension(context: ModelContext) {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return }
        let endedAt = defaults.double(forKey: "session.endedAt")
        guard endedAt > 0 else { return }
        if let active = sessionStore.active,
           Date(timeIntervalSince1970: endedAt) <= active.startedAt {
            return
        }
        finalizeSession(status: .completed, context: context)
        defaults.set(0, forKey: "session.endedAt")
    }

    private func resolveFinalizableSession(context: ModelContext) throws -> FocusSession? {
        let sessions = try context.fetch(FetchDescriptor<FocusSession>())
        if let active = sessionStore.active,
           let record = sessions.first(where: { $0.id == active.id }) {
            return record
        }
        if let persistedID = UserDefaults(suiteName: Self.appGroup)?
            .string(forKey: Self.runningSessionIDKey),
           let uuid = UUID(uuidString: persistedID),
           let record = sessions.first(where: { $0.id == uuid }) {
            return record
        }
        return sessions
            .filter { $0.status == FocusSessionStatus.running.rawValue }
            .sorted(by: { $0.startedAt > $1.startedAt })
            .first
    }

    private func actualDuration(for record: FocusSession) -> TimeInterval {
        if let active = sessionStore.active, active.id == record.id {
            return max(0, active.duration - sessionStore.remaining)
        }
        let elapsed = Date().timeIntervalSince(record.startedAt)
        return max(0, min(record.plannedDuration, elapsed))
    }

    private func saveRunningSessionID(_ id: UUID) {
        UserDefaults(suiteName: Self.appGroup)?.set(id.uuidString, forKey: Self.runningSessionIDKey)
    }

    private func clearRunningSessionID() {
        UserDefaults(suiteName: Self.appGroup)?.removeObject(forKey: Self.runningSessionIDKey)
    }
}

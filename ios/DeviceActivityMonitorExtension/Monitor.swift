import DeviceActivity
import ManagedSettings
import Foundation
import FamilyControls

/// Runs in a separate process. iOS calls these callbacks at the boundaries
/// of `DeviceActivitySchedule` windows. We use them to drop the shield when
/// a Lumen focus session ends (or its strict window expires).
final class LumenMonitor: DeviceActivityMonitor {
    private let store = ManagedSettingsStore(named: .init("LumenShield"))
    private static let appGroup = "group.com.yourorg.lumen"
    private static let runningSessionIDKey = "running.session.id"
    private static let schedulesConfigKey = "schedules.monitor.config"
    private static let sessionActivityName = "LumenFocus"
    private static let activeScheduleCountKey = "schedule.active.count"

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        if let selection = selectionForScheduleActivity(named: activity.rawValue) {
            updateActiveScheduleCount(delta: 1)
            applyShield(selection: selection)
        }
        bumpFlag(key: "session.startedAt")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        if selectionForScheduleActivity(named: activity.rawValue) != nil {
            updateActiveScheduleCount(delta: -1)
        }
        if activity.rawValue == Self.sessionActivityName || (!hasRunningManualSession() && !hasActiveScheduleShield()) {
            clearShield()
        }
        bumpFlag(key: "session.endedAt")
    }

    private func bumpFlag(key: String) {
        let defaults = UserDefaults(suiteName: Self.appGroup)
        defaults?.set(Date().timeIntervalSince1970, forKey: key)
    }

    private func hasRunningManualSession() -> Bool {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return false }
        guard let value = defaults.string(forKey: Self.runningSessionIDKey) else { return false }
        return !value.isEmpty
    }

    private func hasActiveScheduleShield() -> Bool {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return false }
        return defaults.integer(forKey: Self.activeScheduleCountKey) > 0
    }

    private func updateActiveScheduleCount(delta: Int) {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return }
        let current = defaults.integer(forKey: Self.activeScheduleCountKey)
        defaults.set(max(0, current + delta), forKey: Self.activeScheduleCountKey)
    }

    private func selectionForScheduleActivity(named activityName: String) -> FamilyActivitySelection? {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return nil }
        guard let config = defaults.dictionary(forKey: Self.schedulesConfigKey) as? [String: Data] else { return nil }
        guard let data = config[activityName], !data.isEmpty else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    private func applyShield(selection: FamilyActivitySelection) {
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens
    }

    private func clearShield() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        store.shield.webDomains = nil
    }
}

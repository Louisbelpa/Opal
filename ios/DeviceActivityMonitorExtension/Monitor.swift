import DeviceActivity
import ManagedSettings
import Foundation

/// Runs in a separate process. iOS calls these callbacks at the boundaries
/// of `DeviceActivitySchedule` windows. We use them to drop the shield when
/// a Lumen focus session ends (or its strict window expires).
final class LumenMonitor: DeviceActivityMonitor {
    private let store = ManagedSettingsStore(named: .init("LumenShield"))
    private static let appGroup = "group.com.yourorg.lumen"

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        bumpFlag(key: "session.startedAt")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        store.shield.webDomains = nil
        bumpFlag(key: "session.endedAt")
    }

    private func bumpFlag(key: String) {
        let defaults = UserDefaults(suiteName: Self.appGroup)
        defaults?.set(Date().timeIntervalSince1970, forKey: key)
    }
}

import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import Observation

/// Wraps Apple's Screen Time / FamilyControls APIs.
/// Real blocking only works on a physical iOS 17+ device with the Family Controls entitlement.
@Observable
final class BlockingService {
    enum AuthState { case unknown, authorized, denied }

    private let store = ManagedSettingsStore(named: .init("LumenShield"))
    private let center = DeviceActivityCenter()
    private static let activityName = DeviceActivityName("LumenFocus")

    var authState: AuthState = .unknown

    func requestAuthorizationIfNeeded() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authState = .authorized
        } catch {
            authState = .denied
        }
    }

    /// Starts a focus session: applies the shield and schedules a `DeviceActivity` window
    /// so the monitor extension can clear the shield when the session ends.
    func startSession(selection: FamilyActivitySelection, duration: TimeInterval) throws {
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens

        let now = Date()
        let end = now.addingTimeInterval(duration)
        let cal = Calendar.current
        let startComponents = cal.dateComponents([.hour, .minute, .second], from: now)
        let endComponents = cal.dateComponents([.hour, .minute, .second], from: end)

        let schedule = DeviceActivitySchedule(
            intervalStart: startComponents,
            intervalEnd: endComponents,
            repeats: false
        )
        try center.startMonitoring(Self.activityName, during: schedule)
    }

    func stopSession() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        store.shield.webDomains = nil
        center.stopMonitoring([Self.activityName])
    }
}

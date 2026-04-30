import Foundation
import Observation

@Observable
@MainActor
final class SessionStore {
    struct Active: Equatable {
        let id: UUID
        let startedAt: Date
        let duration: TimeInterval
        let blocklistID: UUID
        let isStrict: Bool

        var endsAt: Date { startedAt.addingTimeInterval(duration) }
    }

    var active: Active?
    var remaining: TimeInterval = 0

    private var ticker: Task<Void, Never>?

    func start(
        id: UUID = UUID(),
        startedAt: Date = .now,
        duration: TimeInterval,
        blocklistID: UUID,
        strict: Bool
    ) {
        active = Active(id: id, startedAt: startedAt, duration: duration, blocklistID: blocklistID, isStrict: strict)
        remaining = duration
        ticker?.cancel()
        ticker = Task { @MainActor [weak self] in
            while !Task.isCancelled, let self, let active = self.active {
                let r = max(0, active.endsAt.timeIntervalSinceNow)
                self.remaining = r
                if r == 0 { self.complete(); break }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    func cancel() {
        ticker?.cancel()
        active = nil
        remaining = 0
    }

    func complete() {
        ticker?.cancel()
        active = nil
        remaining = 0
    }

    var progress: Double {
        guard let a = active, a.duration > 0 else { return 0 }
        return 1 - (remaining / a.duration)
    }

    static func formatted(_ interval: TimeInterval) -> String {
        let total = Int(interval.rounded())
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }
}

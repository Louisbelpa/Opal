import Foundation
import Observation

@Observable
final class SessionStore {
    struct Active: Equatable {
        let startedAt: Date
        let duration: TimeInterval
        let blocklistID: UUID
        let isStrict: Bool

        var endsAt: Date { startedAt.addingTimeInterval(duration) }
    }

    var active: Active?
    var remaining: TimeInterval = 0

    private var ticker: Task<Void, Never>?

    func start(duration: TimeInterval, blocklistID: UUID, strict: Bool) {
        active = Active(startedAt: .now, duration: duration, blocklistID: blocklistID, isStrict: strict)
        remaining = duration
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled, let self, let active = self.active {
                let r = max(0, active.endsAt.timeIntervalSinceNow)
                await MainActor.run { self.remaining = r }
                if r == 0 { await MainActor.run { self.complete() }; break }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    func cancel() {
        ticker?.cancel()
        active = nil
        remaining = 0
    }

    private func complete() {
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

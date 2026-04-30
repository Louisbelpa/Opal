import Foundation
import Observation
import SwiftData

@Observable
final class GamificationService {
    private(set) var gems: Int = 0
    private(set) var currentStreak: Int = 0
    private(set) var longestStreak: Int = 0
    private(set) var lastSessionDate: Date?

    func sync(from profile: UserProfile) {
        gems = profile.gems
        currentStreak = profile.currentStreak
        longestStreak = profile.longestStreak
        lastSessionDate = profile.lastSessionDate
    }

    func persist(to context: ModelContext) {
        let profile = (try? context.fetch(FetchDescriptor<UserProfile>()).first) ?? {
            let user = UserProfile()
            context.insert(user)
            return user
        }()
        profile.gems = gems
        profile.currentStreak = currentStreak
        profile.longestStreak = longestStreak
        profile.lastSessionDate = lastSessionDate
        try? context.save()
    }

    /// 1 gem per minute focused, +20 % bonus if strict.
    func reward(forDuration duration: TimeInterval, strict: Bool) -> Int {
        let base = Int((duration / 60).rounded())
        let bonus = strict ? Int(Double(base) * 0.2) : 0
        let earned = base + bonus
        gems += earned
        updateStreak()
        return earned
    }

    private func updateStreak(now: Date = .now) {
        let cal = Calendar.current
        defer { lastSessionDate = now }
        guard let last = lastSessionDate else {
            currentStreak = 1
            longestStreak = max(longestStreak, 1)
            return
        }
        if cal.isDate(now, inSameDayAs: last) {
            return
        }
        if let yesterday = cal.date(byAdding: .day, value: -1, to: now),
           cal.isDate(last, inSameDayAs: yesterday) {
            currentStreak += 1
        } else {
            currentStreak = 1
        }
        longestStreak = max(longestStreak, currentStreak)
    }
}

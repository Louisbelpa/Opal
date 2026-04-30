import Foundation
import SwiftData

@MainActor
final class DailyLimitEngine {
    private let calendar = Calendar.current

    func allowedDuration(
        requested: TimeInterval,
        for blocklistID: UUID,
        context: ModelContext
    ) throws -> TimeInterval {
        let rules = try context.fetch(FetchDescriptor<DailyLimitRule>())
            .filter { $0.isEnabled && $0.blocklistID == blocklistID }
        guard !rules.isEmpty else { return requested }

        let currentDateKey = dateKey(for: .now)
        let usages = try context.fetch(FetchDescriptor<DailyLimitUsage>())

        var didResetUsages = false
        for usage in usages where usage.dateKey != currentDateKey {
            usage.consumedMinutes = 0
            usage.dateKey = currentDateKey
            usage.updatedAt = .now
            didResetUsages = true
        }
        if didResetUsages {
            try context.save()
        }

        let usageByRule = Dictionary(uniqueKeysWithValues: usages.map { ($0.ruleID, $0) })
        let remainingBudgetMinutes = rules.map { rule -> Int in
            let consumed = usageByRule[rule.id]?.consumedMinutes ?? 0
            return max(0, rule.dailyBudgetMinutes - consumed)
        }.min() ?? 0
        let maxSeconds = TimeInterval(remainingBudgetMinutes * 60)
        if maxSeconds <= 0 { return 0 }
        return min(requested, maxSeconds)
    }

    func recordConsumption(
        duration: TimeInterval,
        for blocklistID: UUID,
        context: ModelContext
    ) throws {
        let rules = try context.fetch(FetchDescriptor<DailyLimitRule>())
            .filter { $0.isEnabled && $0.blocklistID == blocklistID }
        guard !rules.isEmpty else { return }

        let roundedMinutes = Int((duration / 60).rounded(.up))
        let key = dateKey(for: .now)
        let usages = try context.fetch(FetchDescriptor<DailyLimitUsage>())

        for rule in rules {
            if let existing = usages.first(where: { $0.ruleID == rule.id }) {
                if existing.dateKey != key {
                    existing.dateKey = key
                    existing.consumedMinutes = 0
                }
                existing.consumedMinutes += roundedMinutes
                existing.updatedAt = .now
            } else {
                let usage = DailyLimitUsage(ruleID: rule.id, dateKey: key, consumedMinutes: roundedMinutes)
                context.insert(usage)
            }
        }
        try context.save()
    }

    private func dateKey(for date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}

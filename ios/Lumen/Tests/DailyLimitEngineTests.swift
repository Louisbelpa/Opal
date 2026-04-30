import Testing
import Foundation
import SwiftData
@testable import Lumen

@MainActor
@Suite("DailyLimitEngine")
struct DailyLimitEngineTests {
    @Test("reset journalier avant calcul du budget restant")
    func resetsBeforeAllowedDurationCalculation() throws {
        let context = try makeContext()
        let blocklistID = UUID()
        let rule = DailyLimitRule(name: "Test", blocklistID: blocklistID, dailyBudgetMinutes: 30, isEnabled: true)
        context.insert(rule)
        context.insert(DailyLimitUsage(ruleID: rule.id, dateKey: "2000-01-01", consumedMinutes: 30))
        try context.save()

        let engine = DailyLimitEngine()
        let allowed = try engine.allowedDuration(requested: 30 * 60, for: blocklistID, context: context)

        #expect(allowed == 30 * 60)
    }

    @Test("consommation enregistree une seule fois par cloture")
    func recordConsumptionCreatesSingleUsageEntry() throws {
        let context = try makeContext()
        let blocklistID = UUID()
        let rule = DailyLimitRule(name: "Test", blocklistID: blocklistID, dailyBudgetMinutes: 60, isEnabled: true)
        context.insert(rule)
        try context.save()

        let engine = DailyLimitEngine()
        try engine.recordConsumption(duration: 5 * 60, for: blocklistID, context: context)
        try engine.recordConsumption(duration: 5 * 60, for: blocklistID, context: context)

        let usages = try context.fetch(FetchDescriptor<DailyLimitUsage>())
            .filter { $0.ruleID == rule.id }
        #expect(usages.count == 1)
        #expect(usages.first?.consumedMinutes == 10)
    }

    private func makeContext() throws -> ModelContext {
        let schema = Schema([
            DailyLimitRule.self,
            DailyLimitUsage.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ModelContext(container)
    }
}

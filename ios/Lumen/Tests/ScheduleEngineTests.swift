import Foundation
import Testing
@testable import Lumen

@Suite("ScheduleEngine")
struct ScheduleEngineTests {
    @Test("mapping weekdays ignore invalid values and duplicates")
    func weekdaysMappingIsNormalized() {
        let schedule = Schedule(
            id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(),
            name: "Matin",
            weekdays: [2, 2, 3, 0, 8, 7],
            startMinute: 8 * 60,
            endMinute: 10 * 60,
            isEnabled: true,
            blocklistID: UUID()
        )
        let engine = ScheduleEngine()
        let identifiers = engine.activityIdentifiers(for: schedule)

        #expect(identifiers.count == 3)
        #expect(identifiers[0].hasSuffix(".2"))
        #expect(identifiers[1].hasSuffix(".3"))
        #expect(identifiers[2].hasSuffix(".7"))
    }

    @Test("activity identifiers remain unique across schedules")
    func activityNamesAreUniquePerScheduleID() {
        let weekday = [2]
        let first = Schedule(name: "Matin", weekdays: weekday, startMinute: 8 * 60, endMinute: 9 * 60, isEnabled: true, blocklistID: UUID())
        let second = Schedule(name: "Soir", weekdays: weekday, startMinute: 18 * 60, endMinute: 19 * 60, isEnabled: true, blocklistID: UUID())
        let engine = ScheduleEngine()

        let firstIDs = Set(engine.activityIdentifiers(for: first))
        let secondIDs = Set(engine.activityIdentifiers(for: second))

        #expect(firstIDs.intersection(secondIDs).isEmpty)
    }
}

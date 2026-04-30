import Foundation
@preconcurrency import DeviceActivity
import SwiftData

@MainActor
final class ScheduleEngine {
    private let center = DeviceActivityCenter()
    private static let appGroup = "group.com.yourorg.lumen"
    private static let schedulesConfigKey = "schedules.monitor.config"
    private static let activityPrefix = "LumenSchedule."

    func syncSchedules(context: ModelContext) throws {
        let schedules = try context.fetch(FetchDescriptor<Schedule>())
        let names = allActivityNames(for: schedules)
        center.stopMonitoring(names)
        saveScheduleConfiguration(for: schedules, context: context)

        for schedule in schedules where schedule.isEnabled {
            let startHour = max(0, min(23, schedule.startMinute / 60))
            let startMin = max(0, min(59, schedule.startMinute % 60))
            let endHour = max(0, min(23, schedule.endMinute / 60))
            let endMin = max(0, min(59, schedule.endMinute % 60))
            let validWeekdays = Set(normalizedWeekdays(schedule.weekdays))
            guard !validWeekdays.isEmpty else { continue }

            for weekday in validWeekdays {
                var start = DateComponents()
                start.weekday = weekday
                start.hour = startHour
                start.minute = startMin

                var end = DateComponents()
                end.weekday = weekday
                end.hour = endHour
                end.minute = endMin

                let scheduleInterval = DeviceActivitySchedule(intervalStart: start, intervalEnd: end, repeats: true)
                try center.startMonitoring(activityName(for: schedule, weekday: weekday), during: scheduleInterval)
            }
        }
    }

    private func activityName(for schedule: Schedule, weekday: Int) -> DeviceActivityName {
        DeviceActivityName("\(Self.activityPrefix)\(schedule.id.uuidString).\(weekday)")
    }

    private func allActivityNames(for schedules: [Schedule]) -> [DeviceActivityName] {
        schedules.flatMap { schedule in
            let weekdays = Set(normalizedWeekdays(schedule.weekdays))
            if weekdays.isEmpty {
                return (1...7).map { day in activityName(for: schedule, weekday: day) }
            }
            return weekdays.map { day in activityName(for: schedule, weekday: day) }
        }
    }

    private func saveScheduleConfiguration(for schedules: [Schedule], context: ModelContext) {
        guard let defaults = UserDefaults(suiteName: Self.appGroup) else { return }
        let blocklists = (try? context.fetch(FetchDescriptor<Blocklist>())) ?? []
        let blocklistData = Dictionary(uniqueKeysWithValues: blocklists.map { ($0.id, $0.familyTokensData) })
        var config: [String: Data] = [:]

        for schedule in schedules where schedule.isEnabled {
            guard let tokens = blocklistData[schedule.blocklistID], !tokens.isEmpty else { continue }
            let weekdays = Set(normalizedWeekdays(schedule.weekdays))
            for weekday in weekdays {
                config["\(Self.activityPrefix)\(schedule.id.uuidString).\(weekday)"] = tokens
            }
        }
        defaults.set(config, forKey: Self.schedulesConfigKey)
        // Reset overlap counter to avoid stale shields after monitor resync.
        defaults.set(0, forKey: "schedule.active.count")
    }

    func activityIdentifiers(for schedule: Schedule) -> [String] {
        normalizedWeekdays(schedule.weekdays)
            .map { "\(Self.activityPrefix)\(schedule.id.uuidString).\($0)" }
    }

    private func normalizedWeekdays(_ weekdays: [Int]) -> [Int] {
        Array(Set(weekdays.filter { (1...7).contains($0) })).sorted()
    }
}

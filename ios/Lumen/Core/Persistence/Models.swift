import Foundation
import SwiftData

enum FocusSessionStatus: String, Codable {
    case running
    case completed
    case cancelled
    case interrupted
}

@Model
final class FocusSession {
    @Attribute(.unique) var id: UUID
    var startedAt: Date
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval
    var endedAt: Date?
    var wasStrict: Bool
    var blocklistID: UUID
    var gemsEarned: Int
    var status: String
    var didRecordConsumption: Bool

    init(
        id: UUID = UUID(),
        startedAt: Date = .now,
        plannedDuration: TimeInterval,
        actualDuration: TimeInterval = 0,
        endedAt: Date? = nil,
        wasStrict: Bool = false,
        blocklistID: UUID,
        gemsEarned: Int = 0,
        status: String = FocusSessionStatus.running.rawValue,
        didRecordConsumption: Bool = false
    ) {
        self.id = id
        self.startedAt = startedAt
        self.plannedDuration = plannedDuration
        self.actualDuration = actualDuration
        self.endedAt = endedAt
        self.wasStrict = wasStrict
        self.blocklistID = blocklistID
        self.gemsEarned = gemsEarned
        self.status = status
        self.didRecordConsumption = didRecordConsumption
    }
}

@Model
final class Blocklist {
    @Attribute(.unique) var id: UUID
    var name: String
    var icon: String
    /// `FamilyActivitySelection` encoded with JSONEncoder.
    var familyTokensData: Data

    init(id: UUID = UUID(), name: String, icon: String = "rectangle.stack", familyTokensData: Data = Data()) {
        self.id = id
        self.name = name
        self.icon = icon
        self.familyTokensData = familyTokensData
    }
}

@Model
final class Schedule {
    @Attribute(.unique) var id: UUID
    var name: String
    /// 1 = Sunday … 7 = Saturday (Calendar.current.component(.weekday))
    var weekdays: [Int]
    var startMinute: Int
    var endMinute: Int
    var isEnabled: Bool
    var blocklistID: UUID

    init(
        id: UUID = UUID(),
        name: String,
        weekdays: [Int],
        startMinute: Int,
        endMinute: Int,
        isEnabled: Bool = true,
        blocklistID: UUID
    ) {
        self.id = id
        self.name = name
        self.weekdays = weekdays
        self.startMinute = startMinute
        self.endMinute = endMinute
        self.isEnabled = isEnabled
        self.blocklistID = blocklistID
    }
}

@Model
final class UserProfile {
    var gems: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastSessionDate: Date?

    init(gems: Int = 0, currentStreak: Int = 0, longestStreak: Int = 0, lastSessionDate: Date? = nil) {
        self.gems = gems
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastSessionDate = lastSessionDate
    }
}

@Model
final class DailyLimitRule {
    @Attribute(.unique) var id: UUID
    var name: String
    var blocklistID: UUID
    var dailyBudgetMinutes: Int
    var isEnabled: Bool

    init(
        id: UUID = UUID(),
        name: String,
        blocklistID: UUID,
        dailyBudgetMinutes: Int,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.name = name
        self.blocklistID = blocklistID
        self.dailyBudgetMinutes = dailyBudgetMinutes
        self.isEnabled = isEnabled
    }
}

@Model
final class DailyLimitUsage {
    @Attribute(.unique) var id: UUID
    var ruleID: UUID
    var dateKey: String
    var consumedMinutes: Int
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        ruleID: UUID,
        dateKey: String,
        consumedMinutes: Int = 0,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.ruleID = ruleID
        self.dateKey = dateKey
        self.consumedMinutes = consumedMinutes
        self.updatedAt = updatedAt
    }
}

@Model
final class SessionEvent {
    @Attribute(.unique) var id: UUID
    var sessionID: UUID
    var type: String
    var timestamp: Date
    var notes: String

    init(
        id: UUID = UUID(),
        sessionID: UUID,
        type: String,
        timestamp: Date = .now,
        notes: String = ""
    ) {
        self.id = id
        self.sessionID = sessionID
        self.type = type
        self.timestamp = timestamp
        self.notes = notes
    }
}

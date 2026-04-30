import Foundation
import SwiftData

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

    init(
        id: UUID = UUID(),
        startedAt: Date = .now,
        plannedDuration: TimeInterval,
        actualDuration: TimeInterval = 0,
        endedAt: Date? = nil,
        wasStrict: Bool = false,
        blocklistID: UUID,
        gemsEarned: Int = 0
    ) {
        self.id = id
        self.startedAt = startedAt
        self.plannedDuration = plannedDuration
        self.actualDuration = actualDuration
        self.endedAt = endedAt
        self.wasStrict = wasStrict
        self.blocklistID = blocklistID
        self.gemsEarned = gemsEarned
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

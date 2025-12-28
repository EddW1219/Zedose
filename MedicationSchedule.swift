import Foundation
import SwiftData

@Model
final class MedicationSchedule {

    // MARK: - Kind
    var kindRaw: String

    // MARK: - Repeating rule (calendar-based)
    var startTime: Date?

    var repeatMonths: Int?
    var repeatWeeks: Int?
    var repeatDays: Int?
    var repeatHours: Int?
    var repeatMinutes: Int?

    // MARK: - Fixed times
    @Relationship(deleteRule: .cascade)
    var times: [DailyTime] = []

    // MARK: - Relationship
    var medication: Medication?

    init(
        kind: ScheduleKind,
        medication: Medication? = nil
    ) {
        self.kindRaw = kind.rawValue
        self.medication = medication
    }

    var kind: ScheduleKind {
        get { ScheduleKind(rawValue: kindRaw) ?? .fixedTimes }
        set { kindRaw = newValue.rawValue }
    }
}

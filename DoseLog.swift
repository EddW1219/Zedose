import Foundation
import SwiftData

enum DoseStatus: String, Codable {
    case taken, skipped, snoozed, missed
}

@Model
final class DoseLog {
    var scheduledAt: Date
    var actionedAt: Date?
    var statusRaw: String
    var note: String
    var medication: Medication?

    init(scheduledAt: Date, actionedAt: Date? = nil, status: DoseStatus = .taken, note: String = "", medication: Medication? = nil) {
        self.scheduledAt = scheduledAt
        self.actionedAt = actionedAt
        self.statusRaw = status.rawValue
        self.note = note
        self.medication = medication
    }

    var status: DoseStatus {
        get { DoseStatus(rawValue: statusRaw) ?? .missed }
        set { statusRaw = newValue.rawValue }
    }
}

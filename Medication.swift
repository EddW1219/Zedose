import Foundation
import SwiftData

@Model
final class Medication {
    var name: String
    var dosage: String
    var instructions: String
    var isActive: Bool
    var createdAt: Date
    var notes: String

    @Relationship(deleteRule: .cascade, inverse: \MedicationSchedule.medication)
    var schedules: [MedicationSchedule] = []

    @Relationship(deleteRule: .cascade)
    var doseLogs: [DoseLog] = []

    init(name: String, dosage: String, instructions: String = "", isActive: Bool = true, createdAt: Date = .now, notes: String = "") {
        self.name = name
        self.dosage = dosage
        self.instructions = instructions
        self.isActive = isActive
        self.createdAt = createdAt
        self.notes = notes
    }
}

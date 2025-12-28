import SwiftUI
import SwiftData

struct ScheduleRowView: View {
    let schedule: MedicationSchedule

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titleText)
                .font(.headline)

            Text(detailText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var titleText: String {
        switch schedule.kind {
        case .fixedTimes:
            return "Fixed Times"
        case .repeatingInterval:
            return "Repeating Interval"
        }
    }

    private var detailText: String {
        switch schedule.kind {

        case .fixedTimes:
            if schedule.times.isEmpty {
                return "No times set"
            }

            let sorted = schedule.times.sorted {
                if $0.hour != $1.hour { return $0.hour < $1.hour }
                return $0.minute < $1.minute
            }

            return sorted.map { $0.display }.joined(separator: ", ")

        case .repeatingInterval:
            return repeatingSummary
        }
    }

    private var repeatingSummary: String {
        let start = schedule.startTime?
            .formatted(date: .omitted, time: .shortened) ?? "--:--"

        var parts: [String] = []

        // Pull values (default to 0 if nil)
        let months = schedule.repeatMonths ?? 0
        let weeks = schedule.repeatWeeks ?? 0
        let days = schedule.repeatDays ?? 0
        let hours = schedule.repeatHours ?? 0
        let minutes = schedule.repeatMinutes ?? 0

        if months > 0 { parts.append("\(months) month" + (months == 1 ? "" : "s")) }
        if weeks > 0 { parts.append("\(weeks) week" + (weeks == 1 ? "" : "s")) }
        if days > 0 { parts.append("\(days) day" + (days == 1 ? "" : "s")) }
        if hours > 0 { parts.append("\(hours) hour" + (hours == 1 ? "" : "s")) }
        if minutes > 0 { parts.append("\(minutes) minute" + (minutes == 1 ? "" : "s")) }

        // If user somehow saved all zeros, show a fallback
        if parts.isEmpty {
            return "Starting from \(start), interval not set"
        }

        return "Starting from \(start), every " + parts.joined(separator: ", ")
    }
}

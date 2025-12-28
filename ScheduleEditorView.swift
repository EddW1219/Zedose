import SwiftUI
import SwiftData

struct ScheduleEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let medication: Medication
    let scheduleToEdit: MedicationSchedule?

    @State private var kind: ScheduleKind
    @State private var times: [Date]

    // Repeating interval fields
    @State private var startTime: Date

    @State private var months: Int
    @State private var weeks: Int
    @State private var days: Int
    @State private var hours: Int
    @State private var minutes: Int

    // MARK: - Init
    init(medication: Medication, scheduleToEdit: MedicationSchedule? = nil) {
        self.medication = medication
        self.scheduleToEdit = scheduleToEdit

        if let s = scheduleToEdit {
            _kind = State(initialValue: s.kind)
            _startTime = State(initialValue: s.startTime ?? Date())

            _months = State(initialValue: s.repeatMonths ?? 0)
            _weeks = State(initialValue: s.repeatWeeks ?? 0)
            _days = State(initialValue: s.repeatDays ?? 0)
            _hours = State(initialValue: s.repeatHours ?? 0)
            _minutes = State(initialValue: s.repeatMinutes ?? 0)

            _times = State(
                initialValue: s.times.map {
                    Calendar.current.date(
                        bySettingHour: $0.hour,
                        minute: $0.minute,
                        second: 0,
                        of: Date()
                    ) ?? Date()
                }
            )
        } else {
            _kind = State(initialValue: .fixedTimes)
            _startTime = State(initialValue: Date())

            _months = State(initialValue: 0)
            _weeks = State(initialValue: 0)
            _days = State(initialValue: 0)
            _hours = State(initialValue: 1)
            _minutes = State(initialValue: 0)

            _times = State(initialValue: [Date()])
        }
    }

    var body: some View {
        NavigationStack {
            Form {

                // MARK: Schedule Type
                Section("Schedule Type") {
                    Picker("Type", selection: $kind) {
                        Text("Fixed Times").tag(ScheduleKind.fixedTimes)
                        Text("Repeating Interval").tag(ScheduleKind.repeatingInterval)
                    }
                    .pickerStyle(.segmented)
                }

                // MARK: Fixed Times
                if kind == .fixedTimes {
                    Section("Times") {
                        ForEach(times.indices, id: \.self) { index in
                            DatePicker(
                                "Time",
                                selection: $times[index],
                                displayedComponents: .hourAndMinute
                            )
                        }
                        .onDelete { times.remove(atOffsets: $0) }

                        Button("Add Time") {
                            times.append(Date())
                        }
                    }
                }

                // MARK: Repeating Interval
                if kind == .repeatingInterval {
                    Section("Starting Date & Time") {
                        // Updated to include full date (Year/Month/Day) and Time
                        DatePicker(
                            "Start From",
                            selection: $startTime,
                            displayedComponents: [.date, .hourAndMinute] // This adds the full calendar
                        )
                        .datePickerStyle(.compact)
                    }

                    Section("Repeat Every") {
                        repeatRow("Months", $months, 0...12)
                        repeatRow("Weeks", $weeks, 0...52)
                        repeatRow("Days", $days, 0...31)
                        repeatRow("Hours", $hours, 0...23)
                        repeatRow("Minutes", $minutes, 0...59)
                    }

                    if totalIntervalInMinutes < 1 {
                        Text("Interval must be greater than zero")
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle(scheduleToEdit == nil ? "Add Schedule" : "Edit Schedule")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: - Reusable dropdown row
    private func repeatRow(
        _ title: String,
        _ value: Binding<Int>,
        _ range: ClosedRange<Int>
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Picker("", selection: value) {
                ForEach(range, id: \.self) {
                    Text("\($0)").tag($0)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
    }


    private var totalIntervalInMinutes: Int {
        months * 43200 + weeks * 10080 + days * 1440 + hours * 60 + minutes
    }

    // MARK: - Save
    private func save() {
        let schedule: MedicationSchedule

        if let existing = scheduleToEdit {
            schedule = existing
            schedule.times.removeAll()
        } else {
            schedule = MedicationSchedule(kind: kind, medication: medication)
            medication.schedules.append(schedule)
            modelContext.insert(schedule)
        }

        schedule.kind = kind

        if kind == .fixedTimes {
            schedule.startTime = nil
            schedule.repeatMonths = nil
            schedule.repeatWeeks = nil
            schedule.repeatDays = nil
            schedule.repeatHours = nil
            schedule.repeatMinutes = nil

            for date in times {
                let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                if let h = comps.hour, let m = comps.minute {
                    schedule.times.append(DailyTime(hour: h, minute: m))
                }
            }
        } else {
            schedule.startTime = startTime
            schedule.repeatMonths = months
            schedule.repeatWeeks = weeks
            schedule.repeatDays = days
            schedule.repeatHours = hours
            schedule.repeatMinutes = minutes
        }

        dismiss()
        NotificationManager.shared.scheduleNotifications(for: medication)
    }
}

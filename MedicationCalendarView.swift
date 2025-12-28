import SwiftUI
import SwiftData

struct MedicationCalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var medications: [Medication]
    @Query(sort: \DoseLog.scheduledAt) private var doseLogs: [DoseLog]
    
    @State private var selectedDate = Date()
    @State private var showingProfile = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                
                List {
                    // Logic to find medications due on THIS specific date
                    let dueMeds = medications.filter { $0.isActive && isMedicationDue($0, on: selectedDate) }
                    
                    Section("Schedule for \(selectedDate.formatted(date: .abbreviated, time: .omitted))") {
                        if dueMeds.isEmpty {
                            Text("No medications scheduled").italic().foregroundStyle(.secondary)
                        } else {
                            ForEach(dueMeds) { med in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(med.name).font(.headline)
                                        Text(med.dosage).font(.subheadline).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    
                                    // Check if it was taken
                                    if let log = getLog(for: med, on: selectedDate) {
                                        Button {
                                            modelContext.delete(log) // "Mark Untaken"
                                        } label: {
                                            Label("Taken", systemImage: "checkmark.circle.fill")
                                                .foregroundStyle(.green)
                                        }
                                        .buttonStyle(.plain)
                                    } else {
                                        Button("Mark Taken") {
                                            logDose(for: med, on: selectedDate)
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingProfile = true } label: { Image(systemName: "person.circle") }
                }
            }
            .sheet(isPresented: $showingProfile) { ProfileView() }
        }
    }

    // Calculation logic based on your existing Schedule model
    private func isMedicationDue(_ med: Medication, on date: Date) -> Bool {
        guard let s = med.schedules.first, let start = s.startTime else { return false }
        
        // If it's a daily fixed time, it's always due
        if s.kind == .fixedTimes { return true }
        
        // Calculating intervals based on your repeat logic
        let interval = (s.repeatMonths ?? 0) * 43200 +
                       (s.repeatWeeks ?? 0) * 10080 +
                       (s.repeatDays ?? 0) * 1440 +
                       (s.repeatHours ?? 0) * 60 +
                       (s.repeatMinutes ?? 0)
        
        let diff = Calendar.current.dateComponents([.minute], from: Calendar.current.startOfDay(for: start), to: Calendar.current.startOfDay(for: date)).minute ?? 0
        
        return diff >= 0 && diff % max(1, interval) == 0
    }

    private func getLog(for med: Medication, on date: Date) -> DoseLog? {
        doseLogs.first { Calendar.current.isDate($0.scheduledAt, inSameDayAs: date) && $0.medication?.id == med.id }
    }

    private func logDose(for med: Medication, on date: Date) {
        let newLog = DoseLog(scheduledAt: date, actionedAt: Date(), status: .taken, medication: med)
        modelContext.insert(newLog)
    }
}

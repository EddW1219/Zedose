import SwiftUI
import SwiftData

struct MedicationDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var systemEditMode
    @State private var speechManager = SpeechManager()
    @State private var activeField: String?

    let medication: Medication
    @State private var name: String
    @State private var dosage: String
    @State private var instructions: String
    @State private var isActive: Bool

    private var isEditing: Bool { systemEditMode?.wrappedValue.isEditing ?? false }

    init(medication: Medication) {
        self.medication = medication
        _name = State(initialValue: medication.name)
        _dosage = State(initialValue: medication.dosage)
        _instructions = State(initialValue: medication.instructions)
        _isActive = State(initialValue: medication.isActive)
    }

    var body: some View {
        List {
            Section("Medication Details") {
                HStack {
                    Text("Name:").frame(width: 80, alignment: .leading)
                    TextField("", text: $name).disabled(!isEditing)
                    if isEditing { micButton(for: $name, id: "name") }
                }
                HStack {
                    Text("Doses:").frame(width: 80, alignment: .leading)
                    TextField("", text: $dosage).disabled(!isEditing)
                    if isEditing { micButton(for: $dosage, id: "dose") }
                }
                if isEditing { Toggle("Active", isOn: $isActive).tint(.green) }
            }

            Section("Instructions") {
                HStack(alignment: .top) {
                    TextEditor(text: $instructions).frame(minHeight: 100).disabled(!isEditing)
                    if isEditing { micButton(for: $instructions, id: "inst") }
                }
            }

            // Your existing Schedules Section (Unchanged)
            Section("Schedules") {
                if medication.schedules.isEmpty {
                    Text("No schedules").foregroundStyle(.secondary)
                } else {
                    ForEach(medication.schedules) { schedule in
                        ScheduleRowView(schedule: schedule) // Using your row view
                    }
                    .onDelete(perform: deleteSchedules) // Using your delete logic
                }
            }
        }
        .navigationTitle(name)
        .toolbar { EditButton() }
        .onChange(of: isEditing) { oldValue, newValue in
            if oldValue == true && newValue == false { saveChanges() }
        }
    }

    private func saveChanges() {
        medication.name = name
        medication.dosage = dosage
        medication.instructions = instructions
        medication.isActive = isActive
        NotificationManager.shared.scheduleNotifications(for: medication)
    }

    private func deleteSchedules(offsets: IndexSet) {
        for index in offsets {
            let schedule = medication.schedules[index]
            modelContext.delete(schedule)
        }
        NotificationManager.shared.scheduleNotifications(for: medication)
    }

    @ViewBuilder
    private func micButton(for text: Binding<String>, id: String) -> some View {
        Image(systemName: speechManager.isRecording && activeField == id ? "mic.fill" : "mic")
            .foregroundStyle(speechManager.isRecording && activeField == id ? .red : .blue)
            .scaleEffect(speechManager.isRecording && activeField == id ? 1.2 : 1.0)
            .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in
                if !speechManager.isRecording {
                    activeField = id
                    speechManager.startRecording { text.wrappedValue = $0 }
                }
            }.onEnded { _ in
                speechManager.stopRecording()
                activeField = nil
            })
    }
}

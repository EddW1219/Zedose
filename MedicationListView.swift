import SwiftUI
import SwiftData

struct MedicationListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Medication.name) private var medications: [Medication]
    
    @State private var showingAddMedication = false
    @State private var showingProfile = false

    var activeMedications: [Medication] { medications.filter { $0.isActive } }
    var archivedMedications: [Medication] { medications.filter { !$0.isActive } }

    var body: some View {
        NavigationStack {
            List {
                Section("Current Medications") {
                    ForEach(activeMedications) { med in
                        NavigationLink(destination: MedicationDetailView(medication: med)) {
                            VStack(alignment: .leading) {
                                Text(med.name).font(.headline)
                                Text(med.dosage).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button { toggleArchive(med) } label: { Label("Archive", systemImage: "archivebox") }.tint(.orange)
                        }
                    }
                    .onDelete { deleteMedications(at: $0, from: activeMedications) }
                }
                
                if !archivedMedications.isEmpty {
                    Section("Archive") {
                        ForEach(archivedMedications) { med in
                            NavigationLink(destination: MedicationDetailView(medication: med)) {
                                Text(med.name).foregroundStyle(.secondary)
                            }
                            .swipeActions(edge: .leading) {
                                Button { toggleArchive(med) } label: { Label("Activate", systemImage: "checkmark.circle") }.tint(.green)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Medications")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showingAddMedication = true } label: { Image(systemName: "plus") }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    EditButton()
                    Button { showingProfile = true } label: { Image(systemName: "person.circle") }
                }
            }
            .sheet(isPresented: $showingAddMedication) { AddMedicationView() }
            .sheet(isPresented: $showingProfile) { ProfileView() }
        }
    }

    private func toggleArchive(_ med: Medication) {
        withAnimation {
            med.isActive.toggle()
            if !med.isActive {
                NotificationManager.shared.removeNotifications(withPrefix: "med-\(med.persistentModelID)")
            } else {
                NotificationManager.shared.scheduleNotifications(for: med)
            }
        }
    }

    private func deleteMedications(at offsets: IndexSet, from list: [Medication]) {
        for index in offsets {
            let med = list[index]
            NotificationManager.shared.removeNotifications(withPrefix: "med-\(med.persistentModelID)")
            modelContext.delete(med)
        }
    }
}

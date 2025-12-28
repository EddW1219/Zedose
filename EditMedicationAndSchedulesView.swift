//
//  EditMedicationAndSchedulesView.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import SwiftUI
import SwiftData

struct EditMedicationAndSchedulesView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var medication: Medication

    @State private var showingAddSchedule = false
    @State private var selectedSchedule: MedicationSchedule?

    var body: some View {
        NavigationStack {
            List {
                // MARK: Medication Info
                Section("Medication") {
                    TextField("Name", text: $medication.name)
                    TextField("Dosage", text: $medication.dosage)
                }

                Section("Notes / Instructions") {
                    TextField(
                        "Optional notes",
                        text: $medication.notes,
                        axis: .vertical
                    )
                }

                // MARK: Schedules
                Section("Schedules") {
                    if medication.schedules.isEmpty {
                        Text("No schedules")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(medication.schedules) { schedule in
                            Button {
                                selectedSchedule = schedule
                                showingAddSchedule = true
                            } label: {
                                ScheduleRowView(schedule: schedule)
                            }
                        }
                        .onDelete(perform: deleteSchedules)
                    }

                    Button {
                        selectedSchedule = nil
                        showingAddSchedule = true
                    } label: {
                        Label("Add Schedule", systemImage: "clock")
                    }
                }
            }
            .navigationTitle("Edit Medication")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingAddSchedule) {
                ScheduleEditorView(
                    medication: medication,
                    scheduleToEdit: selectedSchedule
                )
            }
        }
    }

    private func deleteSchedules(offsets: IndexSet) {
        for index in offsets {
            let schedule = medication.schedules[index]
            medication.schedules.remove(at: index)
            modelContext.delete(schedule)
        }
    }
}

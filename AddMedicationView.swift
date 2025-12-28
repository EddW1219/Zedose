//
//  AddMedicationView.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import SwiftUI
import SwiftData

struct AddMedicationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var dosage: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Medication") {
                    TextField("Name (e.g. Metformin)", text: $name)
                    TextField("Dosage (e.g. 500 mg)", text: $dosage)
                }

                Section("Notes / Instructions") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("Add Medication")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveMedication()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                }
            }
        }
    }

    private func saveMedication() {
        let medication = Medication(
            name: name,
            dosage: dosage,
            notes: notes
        )

        modelContext.insert(medication)
        dismiss()
    }
}

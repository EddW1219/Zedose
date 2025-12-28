//
//  EditMedicationView.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import SwiftUI
import SwiftData

struct EditMedicationView: View {
    @Environment(\.dismiss) private var dismiss

    // SwiftData object (live reference)
    @Bindable var medication: Medication

    var body: some View {
        NavigationStack {
            Form {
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
            }
            .navigationTitle("Edit Medication")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

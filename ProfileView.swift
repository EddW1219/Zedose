//
//  ProfileView.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var doseLogs: [DoseLog]

    var body: some View {
        NavigationStack {
            List {
                Section("Health Profile") {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text("User").foregroundStyle(.secondary)
                    }
                }

                Section("Data Management") {
                    Button(role: .destructive) {
                        clearAllLogs()
                    } label: {
                        Label("Clear Dose History", systemImage: "trash")
                    }
                }
                
                Section("App Information") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0").foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func clearAllLogs() {
        for log in doseLogs {
            modelContext.delete(log)
        }
    }
}

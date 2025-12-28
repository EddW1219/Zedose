//
//  ZedoseApp.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//

import SwiftUI
import SwiftData

@main
struct ZedoseApp: App {

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Medication.self,
            MedicationSchedule.self,
            DailyTime.self,
            DoseLog.self
        ])

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    NotificationManager.shared.requestPermission()
                }
        }
        .modelContainer(sharedModelContainer)
    }

}

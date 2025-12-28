import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: List
            MedicationListView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            // Tab 2: Calendar
            MedicationCalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)

            // Tab 3: Voice Intake (The Wizard)
            VoiceWizardView()
                .tabItem {
                    Label("Voice", systemImage: "mic.fill")
                }
                .tag(2)
        }
    }
}

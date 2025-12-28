//
//  NotificationManager.swift
//  Zedose
//

import Foundation
import UserNotifications
import SwiftData

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    // MARK: - Permission

    func requestPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Notification permission error:", error)
                }
                print("Notifications granted:", granted)
            }
        }
    }
}

// MARK: - Single fixed-time notification

extension NotificationManager {

    private func scheduleCalendarNotification(
        id: String,
        title: String,
        body: String,
        hour: Int,
        minute: Int
    ) {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: id,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - Remove notifications

extension NotificationManager {

    func removeNotifications(withPrefix prefix: String) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let ids = requests
                .map(\.identifier)
                .filter { $0.hasPrefix(prefix) }

            UNUserNotificationCenter.current()
                .removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}

// MARK: - Schedule notifications from Medication schedules

extension NotificationManager {

    func scheduleNotifications(for medication: Medication) {

        let prefix = "med-\(medication.persistentModelID)"

        // 1️⃣ Remove existing notifications for this medication
        removeNotifications(withPrefix: prefix)

        // 2️⃣ Rebuild notifications
        for schedule in medication.schedules {

            switch schedule.kind {

            // MARK: Fixed Times (daily)
            case .fixedTimes:
                for time in schedule.times {
                    let id = "\(prefix)-\(time.hour)-\(time.minute)"

                    scheduleCalendarNotification(
                        id: id,
                        title: "Take \(medication.name)",
                        body: medication.dosage,
                        hour: time.hour,
                        minute: time.minute
                    )
                }

            // MARK: Repeating Interval (hours + minutes)
            case .repeatingInterval:
                let hours = schedule.repeatHours ?? 0
                let minutes = schedule.repeatMinutes ?? 0

                let totalSeconds =
                    TimeInterval(hours * 3600 + minutes * 60)

                // iOS rule: repeating interval must be ≥ 60 seconds
                guard totalSeconds >= 60 else {
                    print("Interval too short, skipping notification")
                    continue
                }

                let id = "\(prefix)-interval-\(hours)h-\(minutes)m"

                let content = UNMutableNotificationContent()
                content.title = "Take \(medication.name)"
                content.body = medication.dosage
                content.sound = .default

                let trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: totalSeconds,
                    repeats: true
                )

                let request = UNNotificationRequest(
                    identifier: id,
                    content: content,
                    trigger: trigger
                )

                UNUserNotificationCenter.current().add(request)
            }
        }
    }
}

//
//  NotificationService.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import Foundation
import OSLog
import UserNotifications

@MainActor
class NotificationService: ObservableObject {

    func sendUpdateNotification(count: Int, packages: [BrewPackage], dontNotify: Bool) async {
        guard !dontNotify else { return }

        let center = UNUserNotificationCenter.current()

        // Check if we have permission
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()

        if count == 1 {
            content.title = "Update Available"
            content.body = "\(packages.first?.name ?? "Package") can be upgraded."
        } else {
            content.title = "Updates Available"
            content.body = "\(count) packages can be upgraded."
        }

        content.sound = UNNotificationSound.default

        let request = UNNotificationRequest(
            identifier: "brewlet_update_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )

        do {
            try await center.add(request)
        } catch {
            os_log("Failed to schedule notification: %@", type: .error, error.localizedDescription)
        }
    }

    func sendErrorNotification(title: String, message: String) async {
        let center = UNUserNotificationCenter.current()

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = UNNotificationSound.default

        let request = UNNotificationRequest(
            identifier: "brewlet_error_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )

        do {
            try await center.add(request)
        } catch {
            os_log(
                "Failed to schedule error notification: %@", type: .error,
                error.localizedDescription)
        }
    }
}

//
//  BrewletApp.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI
import UserNotifications

@main
struct BrewletApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra("Brewlet", systemImage: "cup.and.saucer") {
            ContentView()
                .environmentObject(appState)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(appState)
        }
    }

    init() {
        // Request notification permissions
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
}

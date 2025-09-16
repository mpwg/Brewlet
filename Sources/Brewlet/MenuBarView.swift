//
//  MenuBarView.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingPreferences = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with status
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "cup.and.saucer.fill")
                        .foregroundColor(appState.outdatedPackageCount > 0 ? .orange : .primary)
                    Text("Brewlet \(appState.appVersion)")
                        .font(.headline)
                    Spacer()
                    if appState.isUpdating {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                }

                Text(appState.statusMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if let lastUpdate = appState.lastUpdateDate {
                    Text("Last updated: \(lastUpdate, style: .relative) ago")
                        .font(.caption)
                        .foregroundColor(Color.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            // Main menu items
            VStack(alignment: .leading, spacing: 0) {
                // Update/Upgrade button
                Button(action: {
                    Task {
                        if appState.outdatedPackageCount > 0 {
                            await appState.upgradeAllPackages()
                        } else {
                            await appState.updatePackages()
                        }
                    }
                }) {
                    HStack {
                        Image(
                            systemName: appState.outdatedPackageCount > 0
                                ? "arrow.up.circle" : "arrow.clockwise")
                        Text(appState.outdatedPackageCount > 0 ? "Upgrade All" : "Update")
                    }
                }
                .disabled(appState.isUpdating)
                .buttonStyle(MenuButtonStyle())

                // Outdated packages
                if appState.outdatedPackageCount > 0 {
                    PackageListView()
                        .environmentObject(appState)
                }

                Divider()

                // Services
                if !appState.services.isEmpty {
                    ServicesView()
                        .environmentObject(appState)

                    Divider()
                }

                // Other actions
                Button("Cleanup") {
                    Task {
                        await appState.cleanup()
                    }
                }
                .disabled(appState.isUpdating)
                .buttonStyle(MenuButtonStyle())

                Button("Export Package List") {
                    Task {
                        await appState.exportPackageList()
                    }
                }
                .buttonStyle(MenuButtonStyle())

                Divider()

                // Settings and Quit
                Button("Settings...") {
                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                }
                .buttonStyle(MenuButtonStyle())

                Button("Quit Brewlet") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(MenuButtonStyle())
            }
        }
        .frame(minWidth: 280, maxWidth: 320)
    }
}

struct MenuButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(configuration.isPressed ? Color.accentColor.opacity(0.2) : Color.clear)
            .contentShape(Rectangle())
    }
}

#Preview {
    MenuBarView()
        .environmentObject(AppState())
}

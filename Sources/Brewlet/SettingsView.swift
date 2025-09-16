//
//  SettingsView.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            GeneralSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Image(systemName: "gear")
                    Text("General")
                }

            UpdateSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Image(systemName: "arrow.clockwise")
                    Text("Updates")
                }

            AdvancedSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Image(systemName: "terminal")
                    Text("Advanced")
                }
        }
        .frame(width: 500, height: 400)
    }
}

struct GeneralSettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            Section(header: Text("Update Preferences")) {
                Toggle(
                    "Include dependency packages in outdated list",
                    isOn: $appState.includeDependencies
                )
                .help("Show packages that are dependencies of other packages in the outdated list")

                Toggle("Automatically upgrade packages", isOn: $appState.autoUpgrade)
                    .help("Automatically upgrade packages when updates are available")

                Toggle("Don't upgrade casks", isOn: $appState.dontUpgradeCasks)
                    .help("Only upgrade formulae, skip casks when upgrading")
            }

            Section(header: Text("Notifications")) {
                Toggle("Disable update notifications", isOn: $appState.dontNotify)
                    .help("Don't show notifications when updates are available")
            }

            Section(header: Text("Privacy")) {
                Toggle("Share analytics with Homebrew", isOn: $appState.shareAnalytics)
                    .help("Help improve Homebrew by sharing anonymous usage data")
                    .onChange(of: appState.shareAnalytics) { _, _ in
                        Task {
                            await appState.toggleAnalytics()
                        }
                    }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct UpdateSettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            Section(header: Text("Update Interval")) {
                VStack(alignment: .leading) {
                    Text("Check for updates every: \(updateIntervalText)")
                        .font(.subheadline)

                    Slider(value: $appState.updateInterval, in: 0...86400, step: 3600) {
                        Text("Update Interval")
                    } minimumValueLabel: {
                        Text("Never")
                    } maximumValueLabel: {
                        Text("24h")
                    }
                    .onChange(of: appState.updateInterval) { _, _ in
                        appState.updateTimer()
                    }
                }
            }

            Section(header: Text("Last Update")) {
                if let lastUpdate = appState.lastUpdateDate {
                    Text("Last updated: \(lastUpdate, formatter: dateFormatter)")
                } else {
                    Text("Never updated")
                        .foregroundColor(.secondary)
                }

                Button("Update Now") {
                    Task {
                        await appState.updatePackages()
                    }
                }
                .disabled(appState.isUpdating)
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var updateIntervalText: String {
        if appState.updateInterval == 0 {
            return "Never"
        } else {
            let hours = Int(appState.updateInterval / 3600)
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
}

struct AdvancedSettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var customPath = ""
    @State private var selectedBrewPath: BrewPath = .auto

    enum BrewPath: CaseIterable {
        case auto, appleSilicon, intel, custom

        var title: String {
            switch self {
            case .auto: return "Automatic"
            case .appleSilicon: return "Apple Silicon (/opt/homebrew/bin/brew)"
            case .intel: return "Intel (/usr/local/bin/brew)"
            case .custom: return "Custom Path"
            }
        }

        var path: String {
            switch self {
            case .auto, .appleSilicon: return "/opt/homebrew/bin/brew"
            case .intel: return "/usr/local/bin/brew"
            case .custom: return ""
            }
        }
    }

    var body: some View {
        Form {
            Section(header: Text("Homebrew Path")) {
                Picker("Brew executable path", selection: $selectedBrewPath) {
                    ForEach(BrewPath.allCases, id: \.self) { path in
                        Text(path.title).tag(path)
                    }
                }
                .pickerStyle(.radioGroup)

                if selectedBrewPath == .custom {
                    TextField("Custom brew path", text: $customPath)
                        .textFieldStyle(.roundedBorder)
                }

                Text("Current path: \(appState.brewPath)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section(header: Text("Maintenance")) {
                Button("Clean up Homebrew") {
                    Task {
                        await appState.cleanup()
                    }
                }
                .disabled(appState.isUpdating)

                Button("Export Package List") {
                    Task {
                        await appState.exportPackageList()
                    }
                }
            }

            Section(header: Text("Logs")) {
                Button("Open Log File") {
                    openLogFile()
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            updateBrewPathSelection()
        }
        .onChange(of: selectedBrewPath) { _, newValue in
            updateBrewPath()
        }
        .onChange(of: customPath) { _, _ in
            if selectedBrewPath == .custom {
                updateBrewPath()
            }
        }
    }

    private func updateBrewPathSelection() {
        switch appState.brewPath {
        case "/opt/homebrew/bin/brew":
            selectedBrewPath = .appleSilicon
        case "/usr/local/bin/brew":
            selectedBrewPath = .intel
        default:
            selectedBrewPath = .custom
            customPath = appState.brewPath
        }
    }

    private func updateBrewPath() {
        let newPath = selectedBrewPath == .custom ? customPath : selectedBrewPath.path
        appState.brewPath = newPath
    }

    private func openLogFile() {
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let logDir = homeDir.appendingPathComponent("Library/Logs/Brewlet")
        let logFile = logDir.appendingPathComponent("brewlet.log")

        NSWorkspace.shared.open(logFile)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}

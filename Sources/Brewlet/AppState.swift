//
//  AppState.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import Combine
import Foundation
import OSLog
import SwiftUI
import UserNotifications

@MainActor
class AppState: ObservableObject {
    @Published var packages: [BrewPackage] = []
    @Published var services: [Service] = []
    @Published var isUpdating = false
    @Published var lastUpdateDate: Date?
    @Published var statusMessage = "Checking..."
    @Published var outdatedPackageCount = 0

    private var timer: Timer?
    private let brewService = BrewService()
    private let notificationService = NotificationService()

    // Settings
    @AppStorage("updateInterval") var updateInterval: Double = 3600  // 1 hour default
    @AppStorage("includeDependencies") var includeDependencies = false
    @AppStorage("shareAnalytics") var shareAnalytics = false
    @AppStorage("autoUpgrade") var autoUpgrade = false
    @AppStorage("dontNotify") var dontNotify = false
    @AppStorage("dontUpgradeCasks") var dontUpgradeCasks = false
    @AppStorage("brewPath") var brewPath = BrewService.defaultBrewPath

    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }

    var outdatedPackages: [BrewPackage] {
        packages.filter { package in
            if includeDependencies {
                return package.outdated
            } else {
                return package.outdated && package.installed_on_request
            }
        }
    }

    init() {
        Task {
            await initialLoad()
            setupTimer()
        }
    }

    deinit {
        timer?.invalidate()
    }

    private func initialLoad() async {
        await syncServices()
        await updatePackages()
        await updateInfo()
        await updateAnalytics()
    }

    private func setupTimer() {
        timer?.invalidate()

        guard updateInterval > 0 else { return }

        timer = Timer.scheduledTimer(withTimeInterval: updateInterval, repeats: true) {
            [weak self] _ in
            Task { @MainActor in
                await self?.updatePackages()
                await self?.updateInfo()
                await self?.updateAnalytics()
                await self?.syncServices()
            }
        }

        os_log("Scheduled timer with interval: %f seconds", type: .info, updateInterval)
    }

    func updateTimer() {
        setupTimer()
    }

    @Published var isAnimating = false

    func updatePackages() async {
        isUpdating = true
        isAnimating = true
        statusMessage = "Updating..."

        do {
            let newPackages = try await brewService.getInstalledPackages()
            packages = newPackages

            let outdated = outdatedPackages
            outdatedPackageCount = outdated.count

            if outdatedPackageCount > 0 {
                statusMessage = "\(outdatedPackageCount) Outdated Packages"

                if autoUpgrade {
                    await upgradeAllPackages()
                }

                // Send notification for new updates
                await notificationService.sendUpdateNotification(
                    count: outdatedPackageCount,
                    packages: outdated,
                    dontNotify: dontNotify
                )
            } else {
                statusMessage = "Packages are up-to-date"
            }

            lastUpdateDate = Date()
        } catch {
            statusMessage = "Update failed"
            os_log("Update failed: %@", type: .error, error.localizedDescription)
        }

        isUpdating = false
        isAnimating = false
    }

    func upgradeAllPackages() async {
        isUpdating = true
        isAnimating = true
        statusMessage = "Upgrading..."

        do {
            try await brewService.upgradeAllPackages(dontUpgradeCasks: dontUpgradeCasks)
            await updatePackages()  // Refresh after upgrade
        } catch {
            os_log("Upgrade failed: %@", type: .error, error.localizedDescription)
        }

        isUpdating = false
        isAnimating = false
    }

    func upgradePackage(_ package: BrewPackage) async {
        isUpdating = true

        do {
            try await brewService.upgradePackage(package.name)
            await updatePackages()  // Refresh after upgrade
        } catch {
            os_log(
                "Upgrade of %@ failed: %@", type: .error, package.name, error.localizedDescription)
        }

        isUpdating = false
    }

    func cleanup() async {
        do {
            try await brewService.cleanup()
            await updateInfo()
        } catch {
            os_log("Cleanup failed: %@", type: .error, error.localizedDescription)
        }
    }

    func updateInfo() async {
        do {
            _ = try await brewService.getInfo()
            // Update any statistics or info as needed
        } catch {
            os_log("Info update failed: %@", type: .error, error.localizedDescription)
        }
    }

    func updateAnalytics() async {
        do {
            let analyticsState = try await brewService.getAnalyticsState()
            shareAnalytics = analyticsState
        } catch {
            os_log("Analytics check failed: %@", type: .error, error.localizedDescription)
        }
    }

    func toggleAnalytics() async {
        do {
            try await brewService.setAnalytics(!shareAnalytics)
            shareAnalytics.toggle()
        } catch {
            os_log("Analytics toggle failed: %@", type: .error, error.localizedDescription)
        }
    }

    func syncServices() async {
        do {
            services = try await brewService.getServices()
        } catch {
            os_log("Service sync failed: %@", type: .error, error.localizedDescription)
        }
    }

    func toggleService(_ service: Service) async {
        do {
            let command = service.isStopped == true ? "start" : "stop"
            try await brewService.serviceCommand(command, service: service.name)
            await syncServices()  // Refresh services
        } catch {
            os_log("Service toggle failed: %@", type: .error, error.localizedDescription)
        }
    }

    func exportPackageList() async {
        do {
            try await brewService.exportPackageList()
            os_log("Package list exported successfully", type: .info)
        } catch {
            os_log("Export failed: %@", type: .error, error.localizedDescription)
        }
    }

    func serviceCommand(_ command: String, service: String?) async {
        do {
            try await brewService.serviceCommand(command, service: service)
            await syncServices()
        } catch {
            os_log("Service command failed: %@", type: .error, error.localizedDescription)
        }
    }
}

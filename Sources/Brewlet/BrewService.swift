//
//  BrewService.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import Foundation
import OSLog

@MainActor
class BrewService: ObservableObject {
    static var defaultBrewPath: String {
        #if arch(arm64)
            return "/opt/homebrew/bin/brew"
        #else
            return "/usr/local/bin/brew"
        #endif
    }

    private let brewPath: String

    init(brewPath: String? = nil) {
        self.brewPath = brewPath ?? Self.defaultBrewPath
    }

    enum BrewError: LocalizedError {
        case commandFailed(String)
        case invalidOutput
        case packageNotFound(String)

        var errorDescription: String? {
            switch self {
            case .commandFailed(let message):
                return "Brew command failed: \(message)"
            case .invalidOutput:
                return "Invalid output from brew command"
            case .packageNotFound(let name):
                return "Package not found: \(name)"
            }
        }
    }

    func getInstalledPackages() async throws -> [BrewPackage] {
        let data = try await runCommand(["info", "--json=v2", "--installed"])
        return try await packagesFromJson(jsonData: data)
    }

    func upgradeAllPackages(dontUpgradeCasks: Bool = false) async throws {
        var args = ["upgrade"]
        if dontUpgradeCasks {
            args.append("--formula")
        }
        _ = try await runCommand(args)
        os_log("Successfully upgraded all packages", type: .info)
    }

    func upgradePackage(_ packageName: String) async throws {
        _ = try await runCommand(["upgrade", packageName])
        os_log("Successfully upgraded package: %@", type: .info, packageName)
    }

    func updatePackageList() async throws {
        _ = try await runCommand(["update"])
        os_log("Successfully updated package list", type: .info)
    }

    func cleanup() async throws {
        _ = try await runCommand(["cleanup"])
        os_log("Successfully cleaned up", type: .info)
    }

    func getAnalyticsState() async throws -> Bool {
        let data = try await runCommand(["analytics", "state"])
        let output = String(data: data, encoding: .utf8) ?? ""
        return !output.lowercased().contains("disabled")
    }

    func setAnalytics(_ enabled: Bool) async throws {
        let command = enabled ? "on" : "off"
        _ = try await runCommand(["analytics", command])
        os_log("Analytics set to: %@", type: .info, command)
    }

    func getServices() async throws -> [Service] {
        let data = try await runCommand(["services"])
        let output = String(data: data, encoding: .utf8) ?? ""
        let lines = output.components(separatedBy: .newlines)

        var services: [Service] = []

        // Skip header line if present
        let serviceLines = lines.count > 1 ? Array(lines[1...]) : lines

        for line in serviceLines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }

            let parts = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            guard parts.count >= 2 else { continue }

            let serviceName = String(parts[0])
            let isStopped = parts[1] == "stopped"

            services.append(Service(name: serviceName, isStopped: isStopped))
        }

        return services
    }

    func serviceCommand(_ command: String, service: String? = nil) async throws {
        var args = ["services", command]
        if let service = service {
            args.append(service)
        } else {
            args.append("--all")
        }

        _ = try await runCommand(args)
        os_log("Service command executed: %@ %@", type: .info, command, service ?? "all")
    }

    func exportPackageList() async throws {
        let data = try await runCommand(["list", "-1"])

        guard let output = String(data: data, encoding: .utf8) else {
            throw BrewError.invalidOutput
        }

        let downloadsURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)
            .first!
        let fileURL = downloadsURL.appendingPathComponent("brew-packages.txt")

        try output.write(to: fileURL, atomically: true, encoding: .utf8)
        os_log("Package list exported to: %@", type: .info, fileURL.path)
    }

    func getInfo() async throws -> String {
        let data = try await runCommand(["info"])
        guard let info = String(data: data, encoding: .utf8) else {
            throw BrewError.invalidOutput
        }
        return info
    }

    private func runCommand(_ arguments: [String]) async throws -> Data {
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: brewPath)
            process.arguments = arguments

            let pipe = Pipe()
            let errorPipe = Pipe()
            process.standardOutput = pipe
            process.standardError = errorPipe

            process.terminationHandler = { process in
                let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

                pipe.fileHandleForReading.closeFile()
                errorPipe.fileHandleForReading.closeFile()

                if process.terminationStatus == 0 {
                    continuation.resume(returning: outputData)
                } else {
                    let errorMessage = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                    continuation.resume(throwing: BrewError.commandFailed(errorMessage))
                }
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

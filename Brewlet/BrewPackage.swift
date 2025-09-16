import Foundation
//
//  Package.swift
//  Brewlet
//
//  Created by zzada on 2/21/20.
//  Modernized with SwiftUI support on 2025-09-16.
//
import OSLog

/// A `brew` Package and some of its metadata.
struct BrewPackage: Codable, Identifiable, Hashable {
    let id = UUID()
    var name: String
    var desc: String?
    var outdated: Bool
    var revision: Int = 0
    var versions: Version
    var installed: [InstalledPackage]

    /// A custom property that is true if any of the installed packages are installed by request,
    /// to make searching and filtering easier.
    var installed_on_request: Bool

    private enum CodingKeys: String, CodingKey {
        case name, desc, outdated, revision, versions, installed
    }

    init(
        name: String, desc: String? = nil, outdated: Bool, revision: Int = 0, versions: Version,
        installed: [InstalledPackage], installed_on_request: Bool
    ) {
        self.name = name
        self.desc = desc
        self.outdated = outdated
        self.revision = revision
        self.versions = versions
        self.installed = installed
        self.installed_on_request = installed_on_request
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        desc = try container.decodeIfPresent(String.self, forKey: .desc)
        outdated = try container.decode(Bool.self, forKey: .outdated)
        revision = try container.decodeIfPresent(Int.self, forKey: .revision) ?? 0
        versions = try container.decode(Version.self, forKey: .versions)
        installed = try container.decode([InstalledPackage].self, forKey: .installed)
        installed_on_request = installed.contains { $0.installed_on_request }
    }

    /**
     Find the version of the latest _installed_ package.
    
     Assumes that the first item in the list is latest version.
    
     - Returns: The latest version of this package, if installed.
     */
    func getInstalledVersion() -> String? {
        return installed.first?.version
    }

    func getStableVersion() -> String {
        var version = versions.stable
        if revision > 0 {
            version += "_\(revision)"
        }
        return version
    }
}

/// The version of a package.
struct Version: Codable, Hashable {
    var stable: String
}

/// A package that is installed, including its version and metadata (e.g. on request, is a dependency).
struct InstalledPackage: Codable, Hashable {
    var version: String
    var installed_on_request: Bool
    var installed_as_dependency: Bool
}

/// A brew service with its running state.
struct Service: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var isStopped: Bool?

    init(name: String, isStopped: Bool? = nil) {
        self.name = name
        self.isStopped = isStopped
    }
}

/// Deserialize the JSON data from `brew info --json --installed` to a list of `Package` objects.
///
/// - Parameter jsonData: Data representing valid `brew` JSON information.
/// - Returns: A new list of `Package`s.
func packagesFromJson(jsonData: Data) async throws -> [BrewPackage] {
    var packages = [BrewPackage]()

    guard let elements = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
        os_log("Unable to process JSON from `brew info`.", type: .error)
        throw PackageError.invalidJSON
    }

    if let formulae = elements["formulae"] as? [[String: Any]] {
        for element in formulae {
            packages.append(try unpackJsonPackage(element))
        }
    }

    if let casks = elements["casks"] as? [[String: Any]] {
        for element in casks {
            packages.append(try unpackJsonCask(element))
        }
    }

    return packages
}

enum PackageError: Error {
    case invalidJSON
    case missingData
}

private func unpackJsonCask(_ element: [String: Any]) throws -> BrewPackage {
    guard let name = element["token"] as? String else {
        throw PackageError.missingData
    }

    let desc = element["desc"] as? String
    let outdated = element["outdated"] as? Bool ?? false
    let versionString = element["version"] as? String ?? ""
    let version = Version(stable: versionString)

    let installedVersion = element["installed"] as? String ?? ""
    let installedPackages = [
        InstalledPackage(
            version: installedVersion,
            installed_on_request: true,
            installed_as_dependency: false
        )
    ]

    return BrewPackage(
        name: name,
        desc: desc,
        outdated: outdated,
        revision: 0,
        versions: version,
        installed: installedPackages,
        installed_on_request: true
    )
}

private func unpackJsonPackage(_ element: [String: Any]) throws -> BrewPackage {
    guard let name = element["name"] as? String else {
        throw PackageError.missingData
    }

    let desc = element["desc"] as? String
    let outdated = element["outdated"] as? Bool ?? false
    let revision = element["revision"] as? Int ?? 0

    var version = Version(stable: "?")
    if let versionsElement = element["versions"] as? [String: Any],
        let stable = versionsElement["stable"] as? String
    {
        version = Version(stable: stable)
    }

    var installedPackages = [InstalledPackage]()
    if let installedElements = element["installed"] as? [[String: Any]] {
        for installedElement in installedElements {
            let version = installedElement["version"] as? String ?? "Unknown"
            let isRequested = installedElement["installed_on_request"] as? Bool ?? false
            let isDependency = installedElement["installed_as_dependency"] as? Bool ?? false

            installedPackages.append(
                InstalledPackage(
                    version: version,
                    installed_on_request: isRequested,
                    installed_as_dependency: isDependency
                ))
        }
    }

    let isRequested = installedPackages.contains { $0.installed_on_request }

    return BrewPackage(
        name: name,
        desc: desc,
        outdated: outdated,
        revision: revision,
        versions: version,
        installed: installedPackages,
        installed_on_request: isRequested
    )
}

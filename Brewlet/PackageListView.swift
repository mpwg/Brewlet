//
//  PackageListView.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI

struct PackageListView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Outdated Packages")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(appState.outdatedPackages.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.secondary.opacity(0.1))

            // Package list
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(appState.outdatedPackages) { package in
                    PackageRowView(package: package)
                        .environmentObject(appState)
                }
            }
            .frame(maxHeight: 300)
        }
    }
}

struct PackageRowView: View {
    let package: BrewPackage
    @EnvironmentObject var appState: AppState
    @State private var isUpgrading = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(package.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack {
                    Text(package.getInstalledVersion() ?? "?")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Image(systemName: "arrow.right")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    Text(package.getStableVersion())
                        .font(.caption)
                        .foregroundColor(.green)
                }

                if let description = package.desc, !description.isEmpty {
                    Text(description)
                        .font(.caption2)
                        .foregroundColor(Color.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            if isUpgrading {
                ProgressView()
                    .scaleEffect(0.7)
            } else {
                Button("Upgrade") {
                    Task {
                        isUpgrading = true
                        await appState.upgradePackage(package)
                        isUpgrading = false
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .disabled(appState.isUpdating)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.clear)
        .onHover { isHovering in
            // Could add hover effects here
        }
    }
}

#Preview {
    let samplePackage = BrewPackage(
        name: "node",
        desc: "Platform built on V8 to build network applications",
        outdated: true,
        versions: Version(stable: "18.17.0"),
        installed: [
            InstalledPackage(
                version: "18.16.0",
                installed_on_request: true,
                installed_as_dependency: false
            )
        ],
        installed_on_request: true
    )

    PackageRowView(package: samplePackage)
        .environmentObject(AppState())
}

//
//  ServicesView.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI

struct ServicesView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Services")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(appState.services.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.secondary.opacity(0.1))

            // Service control buttons
            HStack(spacing: 8) {
                Button("Start All") {
                    Task {
                        await appState.serviceCommand("start", service: nil)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                Button("Stop All") {
                    Task {
                        await appState.serviceCommand("stop", service: nil)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                Button("Restart All") {
                    Task {
                        await appState.serviceCommand("restart", service: nil)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            // Services list
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(appState.services) { service in
                    ServiceRowView(service: service)
                        .environmentObject(appState)
                }
            }
            .frame(maxHeight: 200)
        }
    }
}

struct ServiceRowView: View {
    let service: Service
    @EnvironmentObject var appState: AppState
    @State private var isToggling = false

    var body: some View {
        HStack {
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)

            Text(service.name)
                .font(.subheadline)

            Spacer()

            if isToggling {
                ProgressView()
                    .scaleEffect(0.7)
            } else {
                Button(buttonTitle) {
                    Task {
                        isToggling = true
                        await appState.toggleService(service)
                        isToggling = false
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }

    private var statusColor: Color {
        guard let isStopped = service.isStopped else { return .gray }
        return isStopped ? .red : .green
    }

    private var buttonTitle: String {
        guard let isStopped = service.isStopped else { return "Toggle" }
        return isStopped ? "Start" : "Stop"
    }
}

#Preview {
    let sampleService = Service(name: "nginx", isStopped: false)

    ServiceRowView(service: sampleService)
        .environmentObject(AppState())
}

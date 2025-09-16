//
//  ContentView.swift
//  Brewlet
//
//  Created by GitHub Copilot on 2025-09-16.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack {
            MenuBarView()
                .environmentObject(appState)
        }
        .frame(width: 300)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}

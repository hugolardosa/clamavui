//
//  ContentView.swift
//  ClamAV
//
//  Created by Hugo Leal on 31/10/2025.
//

import SwiftUI

struct ContentView: View {
    // 1. State to track the currently selected item in the sidebar
        @State private var selectedMenuItem: MenuItem? = MenuItem.allCases.first

        var body: some View {
            // Use NavigationSplitView for the macOS sidebar pattern
            NavigationSplitView {
                // MARK: Sidebar (The main navigation menu)
                List(MenuItem.allCases, selection: $selectedMenuItem) { item in
                    NavigationLink(value: item) {
                        Label(item.title, systemImage: item.icon)
                    }
                }
                .navigationTitle("Main Menu") // Title for the sidebar column
                .listStyle(.sidebar) // Apply the standard Mac sidebar visual style
            } detail: {
                // MARK: Detail (The content that changes based on selection)
                switch selectedMenuItem {
                    case .update:
                        UpdateView()
                    case .settings:
                        SettingsView()
                    case .check:
                        CheckView()
                    default:
                        Text("Select a menu item to see the content.")
                }
            }
        }
}

#Preview {
    ContentView()
}

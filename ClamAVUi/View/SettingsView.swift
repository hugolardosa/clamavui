//
//  DetailView.swift
//  ClamAVUi
//
//  Created by Hugo Leal on 31/10/2025.
//

import SwiftUI

// The view displayed in the main content area
struct SettingsView: View {
    let item : MenuItem = .settings;
    // 1. Persist the path for the ClamAV executable (e.g., /usr/local/bin/clamscan)
        // The path will default to an empty string if not set.
        @AppStorage(SettingsKey.clamAVPath)
        private var clamAVPath: String = "/opt/homebrew/bin/clamscan"
        
        // 2. Persist the state of the background toggle
        @AppStorage(SettingsKey.runInBackground)
        private var isBackgroundEnabled: Bool = false
        
        var body: some View {
            Form {
                // --- ClamAV Path Setting ---
                    TextField("Caminho para os exe ClamAV executables:", text: $clamAVPath)
                        .textFieldStyle(.roundedBorder) // macOS standard
                        .frame(maxWidth: 400)
                    
                    // Note for the user
                    Text("Example: /usr/local/bin/ or /opt/homebrew/bin/")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Toggle("Run Scheduled Updates in Background", isOn: $isBackgroundEnabled)
                        .onChange(of: isBackgroundEnabled) { newValue in
                            // Call a function to handle system changes (e.g., launchctl setup)
                            handleBackgroundToggle(enabled: newValue)
                        }
                    
                    Text("This controls whether ClamAV checks for database updates automatically. (Ainda não está pronto)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                // Apply padding to keep content neat in the window
            }
            .padding(20)
            .frame(minWidth: 450, minHeight: 250)
        }
        
        // Placeholder function for handling the system-level change
        private func handleBackgroundToggle(enabled: Bool) {
            if enabled {
                print("Background execution enabled. Need to register LaunchAgent/Job.")
                // *** TODO: Implement LaunchAgent/Job setup here ***
            } else {
                print("Background execution disabled. Need to unregister LaunchAgent/Job.")
            }
        }
    }
    

#Preview{
    SettingsView()
}

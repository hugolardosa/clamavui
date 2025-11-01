//
//  DetailView.swift
//  ClamAVUi
//
//  Created by Hugo Leal on 31/10/2025.
//

import SwiftUI

// The view displayed in the main content area
struct UpdateView: View {
    let item : MenuItem = .update;

    // 1. State to hold the output, which will update the Text area
    @State private var outputText: String = "Clique em 'Atualizar' para começar."
    
    // 2. State to disable the button while the command is running
    @State private var isRunning = false
    
    @State private var didSucceed = true
    
    var body: some View {
        VStack(spacing: 20) {
                        
                    // --- Update Button ---
                    Button {
                        // Action: Run the command asynchronously
                        runUpdateCommand()
                    } label: {
                        // Using Label for a standard, clear macOS button look
                        Label("Atualizar", systemImage: "arrow.clockwise.circle.fill")
                    }
                    .controlSize(.large) // Make the button prominent
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunning) // Disable while running to prevent multiple calls
            if isRunning {
                // Show a progress indicator while running
                ProgressView()
            } else if didSucceed {
                                // Show green checkmark on success
                                Image(systemName: "checkmark.circle.fill")
                                    .resizable()
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.green)
                                    .padding(.leading, 10)
                            }
            
                    // --- Output Text Box (ScrollView with Text) ---
                    ScrollView {
                        Text(outputText)
                            .font(.caption) // Smaller font to fit more output
                            .frame(maxWidth: .infinity, alignment: .leading) // Align output to the left
                            .padding()
                    }
                    // Use the standard Mac text background appearance
                    .background(.regularMaterial)
                    .cornerRadius(8)
                    .frame(minHeight: 200, maxHeight: 400) // Give the output area a good size
                    .padding(.horizontal)
                    
                    
                }
                .padding()
                .navigationTitle("Atualizar a BD do ClamAv")
    }
    
    private var executablePath: String = "\(UserDefaults.standard.string(forKey: SettingsKey.clamAVPath) ?? "/opt/homebrew/bin/")freshclam"

    private func runUpdateCommand() {

        // --- 2. Initial UI State Management ---
        isRunning = true
        didSucceed = false
        outputText = "A correr o comando de atualizar ...\n"
        
        // --- 3. CORRECTED ClamAV Configuration ---
        
        // This is the executable we are telling the shell to run
        // It uses the path from your Settings, or the default
        let clamscanCommandPath = executablePath.isEmpty ? "/opt/homebrew/bin/freshclam" : executablePath

        // Build the full command string for the shell
        // We must quote the scanPath in case it has spaces (e.g., "My Documents")
        let commandString = "\(clamscanCommandPath)"
        
        // The executable is the shell itself
        let shellPath = "/bin/zsh"
        
        // The arguments are:
        // 1. "-c" (telling the shell to run a command string)
        // 2. The full command string
        let arguments = ["-c", commandString]

        // --- 4. Execute on a background thread ---
        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            
            // SET THE EXECUTABLE TO THE SHELL
            process.executableURL = URL(fileURLWithPath: shellPath)
            
            // SET THE ARGUMENTS FOR THE SHELL
            process.arguments = arguments
            
            // Set the environment for the shell (helps find Homebrew)
            process.environment = [
                "PATH": "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin",
                "HOME": NSHomeDirectory()
            ]

            // Pipe setup (your code for this was correct)
            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            let fileHandle = pipe.fileHandleForReading

            do {
                try process.run()
                
                // ... (The rest of your function for reading output and handling exit codes is correct) ...
                
                var fullOutput = ""
                while process.isRunning {
                    let data = fileHandle.availableData
                    if !data.isEmpty, let line = String(data: data, encoding: .utf8) {
                        fullOutput += line
                        DispatchQueue.main.async {
                            self.outputText += line
                        }
                    }
                    Thread.sleep(forTimeInterval: 0.1)
                }

                process.waitUntilExit()
                let exitCode = process.terminationStatus

                DispatchQueue.main.async {
                    self.isRunning = false
                    if exitCode == 0 {
                        self.outputText += "\n\n**✅ Atualização com sucesso (Exit Code 0).**"
                        self.didSucceed = true
                    } else if exitCode == 1 {
                        self.outputText += "\n\n**⚠️ Atualização não funcionou**"
                        self.didSucceed = true
                    } else {
                        self.outputText += "\n\n**❌ SCAN FAILED (Exit Code \(exitCode)). Command terminated unexpectedly.**"
                        self.didSucceed = false
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.didSucceed = false
                    // This will now show the *shell* path if it fails
                    self.outputText += "\n\n**❌ ERROR: Failed to execute shell.**\nPath: \(shellPath)\nError: \(error.localizedDescription)"
                }
            }
        }
    }
}

#Preview{
    UpdateView()
}

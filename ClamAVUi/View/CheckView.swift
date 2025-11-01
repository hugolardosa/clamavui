//
//  DetailView.swift
//  ClamAVUi
//
//  Created by Hugo Leal on 31/10/2025.
//

import SwiftUI

// The view displayed in the main content area
struct CheckView: View {

    let item : MenuItem = .check;
    
    // State to manage the currently selected scan area
        @State private var selectedArea: ScanArea = .home
        
        // State for command output and status (remains the same)
        @State private var outputText: String = "Select an area and press 'Start Scan'."
        @State private var isRunning = false
        @State private var didSucceed = true
        
        // NEW: State to hold the path selected by the user
        @State private var customPath: String = NSHomeDirectory()
        
        // NEW: State to control the file/folder picker presentation
        @State private var isShowingFileImporter = false
        
        var body: some View {
            VStack(spacing: 20) {
                
                // --- Scan Selection & Button ---
                HStack {
                    // Picker to choose the scan area (Disk, Home, etc.)
                    Picker("Scan Area", selection: $selectedArea) {
                        ForEach(ScanArea.allCases) { area in
                            Label(area.rawValue, systemImage: area.icon)
                                .tag(area)
                        }
                    }
                    .frame(maxWidth: 300)

                    // Start Scan Button (remains the same)
                    Button {
                        runScanCommand(for: selectedArea)
                    } label: {
                        Label("Start Scan", systemImage: "play.circle.fill")
                    }
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunning || (selectedArea == .custom && customPath.isEmpty)) // Disable if custom path is empty

                    // Status Indicator (remains the same)
                    if isRunning {
                        ProgressView().padding(.leading, 10)
                    } else if didSucceed {
                        Image(systemName: "checkmark.circle.fill")
                            .resizable()
                            .frame(width: 30, height: 30)
                            .foregroundColor(.green)
                            .padding(.leading, 10)
                    }
                }
                .padding(.horizontal)
                
                // --- NEW: Custom Path Input ---
                if selectedArea == .custom {
                    HStack {
                        TextField("Path to file or folder", text: $customPath)
                            .textFieldStyle(.roundedBorder)
                        
                        Button("Browse...") {
                            // Toggle state to show file importer
                            isShowingFileImporter = true
                        }
                    }
                    .padding(.horizontal)
                }
                
                // --- Output Text Box (remains the same) ---
                ScrollView {
                    Text(outputText)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                .background(.regularMaterial)
                .cornerRadius(8)
                .frame(minHeight: 200, maxHeight: .infinity)
                .padding(.horizontal)
                
            }
            .padding()
            .navigationTitle("File Verification")
            
            // --- 2. The File Importer Modifier ---
            .fileImporter(
                isPresented: $isShowingFileImporter,
                allowedContentTypes: [.folder, .item], // Allow selecting folders or any file type
                allowsMultipleSelection: false
            ) { result in
                do {
                    // Get the URL of the selected item
                    guard let selectedURL = try result.get().first else { return }
                    
                    // Set the customPath state to the file system path
                    self.customPath = selectedURL.path(percentEncoded: false)
                } catch {
                    self.outputText += "\nError selecting file: \(error.localizedDescription)"
                }
            }
        }
        
    // Add this at the top of your CheckView, inside the struct
    // This will read the path from your app's Settings
    private var executablePath: String = "\(UserDefaults.standard.string(forKey: SettingsKey.clamAVPath) ?? "/opt/homebrew/bin/")clamscan" // Default path

    private func runScanCommand(for area: ScanArea) {
        // --- 1. Determine the exact path to scan ---
        let scanPath: String
        switch area {
        case .disk:
            scanPath = "/" // Full drive scan
        case .home:
            scanPath = NSHomeDirectory()
        case .applications:
            scanPath = "/Applications"
        case .custom:
            scanPath = customPath
        }

        // --- 2. Initial UI State Management ---
        isRunning = true
        didSucceed = false
        outputText = "Starting ClamAV scan on **'\(scanPath)'**...\n"
        
        // --- 3. CORRECTED ClamAV Configuration ---
        
        // This is the executable we are telling the shell to run
        // It uses the path from your Settings, or the default
        let clamscanCommandPath = executablePath.isEmpty ? "/opt/homebrew/bin/clamscan" : executablePath

        // Build the full command string for the shell
        // We must quote the scanPath in case it has spaces (e.g., "My Documents")
        let commandString = "\(clamscanCommandPath) -r -i \"\(scanPath)\""
        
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
                        self.outputText += "\n\n**✅ SCAN COMPLETE. No threats found (Exit Code 0).**"
                        self.didSucceed = true
                    } else if exitCode == 1 {
                        self.outputText += "\n\n**⚠️ SCAN COMPLETE. Threats found (Exit Code 1). Check output above for details.**"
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
    CheckView()
}


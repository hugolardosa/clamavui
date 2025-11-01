//
//  ScanArea.swift
//  ClamAVUi
//
//  Created by Hugo Leal on 31/10/2025.
//


enum ScanArea: String, CaseIterable, Identifiable {
    case disk = "Entire Disk"
    case home = "Home Directory"
    case applications = "Applications"
    case custom = "Custom Path" // Optional: for flexibility

    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .disk:         return "externaldrive.fill"
        case .home:         return "folder.fill"
        case .applications: return "apps.ipad.landscape"
        case .custom:       return "questionmark.folder"
        }
    }
}

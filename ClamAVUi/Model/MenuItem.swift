//
//  MenuItem.swift
//  ClamAVUi
//
//  Created by Hugo Leal on 31/10/2025.
//


// A model for your sidebar items
enum MenuItem: String, CaseIterable, Identifiable, Hashable {
    case check = "Verificar"
    case update = "Atualizar"
    case settings = "Definições"

    var id: String { rawValue }

    var title: String { rawValue }

    var icon: String {
        switch self {
        case .check:
            return "document.viewfinder"
        case .settings:
            return "gear"
        case .update:
            return "square.and.arrow.down.badge.checkmark"
        }
    }
}

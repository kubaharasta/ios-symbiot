//
//  EnvironmentType.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import Foundation

enum EnvironmentType: Int16, CaseIterable, Identifiable {
    var id: Self { self }
    
    case unknown = 0
    case city = 1
    case nature = 2
    
    var name: String {
        switch self {
        case .unknown:
            return "Unknown"
        case .city:
            return "City"
        case .nature:
            return "Nature"
        }
    }
}

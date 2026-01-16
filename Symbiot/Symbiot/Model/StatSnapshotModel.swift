//
//  StatSnapshotModel.swift
//  Symbiot
//
//  Created by Jakub Harašta on 16.01.2026.
//

import UIKit

struct StatSnapshotModel: Identifiable {
    let id: UUID
    let timestamp: Date
    let stress: Double
    let cleanliness: Double
    let energy: Double
    let happiness: Double
    let hunger: Double
}

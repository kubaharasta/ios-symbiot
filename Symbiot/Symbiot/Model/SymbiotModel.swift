//
//  SymbiotModel.swift
//  Symbiot
//
//  Created by Jakub Harašta on 16.01.2026.
//

import UIKit

struct SymbiotModel: Identifiable {
    let id: UUID
    var name: String
    let createdAt: Date
    var updatedAt: Date
    var state: SymbiotStateModel
    var appearance: SymbiotAppearanceModel
    var snapshots: [StatSnapshotModel]
}

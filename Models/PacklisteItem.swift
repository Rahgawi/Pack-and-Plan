//
//  PacklisteItem.swift
//  Pack and Plan
//
//  Created by Stefanie Seeck on 27.11.24.
//

import Foundation
import SwiftData

@Model
class PacklisteItem: Identifiable {
    var id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

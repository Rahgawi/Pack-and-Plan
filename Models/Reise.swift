//
//  Reise.swift
//  Pack and Plan
//
//  Created by Rahgawi Rajakumaraswamy on 25.11.24.
//

import Foundation
import SwiftData

@Model
class Reise: Identifiable {
    var ort: String
    var anreisedatum: Date?
    var abreisedatum: Date?
    @Relationship(deleteRule: .cascade) var packliste: [PacklisteItem] = []

    init(ort: String, anreisedatum: Date? = nil, abreisedatum: Date? = nil, packliste: [PacklisteItem] = []) {
        self.ort = ort
        self.anreisedatum = anreisedatum
        self.abreisedatum = abreisedatum
        self.packliste = packliste
    }
}

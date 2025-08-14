//
//  PacklisteViewModel.swift
//  Pack and Plan
//
//  Created by Stefanie Seeck on 27.11.24.
//

import SwiftData
import Foundation

@MainActor
class PacklisteViewModel: ObservableObject {
    @Published var packliste: [PacklisteItem]
    @Published var checklistStatus: [Bool]
    @Published var errorMessage: String?
    private var reise: Reise
    private var context: ModelContext?

    init(reise: Reise, context: ModelContext?) {
        self.reise = reise
        self.context = context
        self.packliste = reise.packliste
        self.checklistStatus = Array(repeating: false, count: reise.packliste.count)
    }

    func addPacklisteItem(_ itemName: String) {
        guard !itemName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Der Punkt darf nicht leer sein."
            return
        }
        let newItem = PacklisteItem(id: UUID(), name: itemName)
        packliste.append(newItem)
        checklistStatus.append(false)
        saveChanges()
    }

    func deletePacklisteItem(at index: Int) {
        guard packliste.indices.contains(index) else { return }
        packliste.remove(at: index)
        checklistStatus.remove(at: index)
        saveChanges()
    }

    func editPacklisteItem(at index: Int, with newName: String) {
        guard packliste.indices.contains(index), !newName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Ungültiger Name."
            return
        }
        packliste[index].name = newName
        saveChanges()
    }

    private func saveChanges() {
        DispatchQueue.main.async {
            self.reise.packliste = self.packliste
            if let context = self.context {
                do {
                    try context.save()
                } catch {
                    self.errorMessage = "Fehler beim Speichern: \(error.localizedDescription)"
                }
            }
        }
    }
}


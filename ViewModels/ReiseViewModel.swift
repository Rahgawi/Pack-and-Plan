//
//  ReiseViewModel.swift
//  Reiseplaner
//
//  Created by Rahgawi Rajakumaraswamy on 25.11.24.
//

import Foundation
import SwiftData

class ReiseViewModel: ObservableObject {
    
    @Published var reisen: [Reise] = []
    @Published var errorMessage: String?
    
    var context: ModelContext?
    
    init(context: ModelContext?) {
        self.context = context
        loadReisen()
    }
    
    // Methode: Neue Reise hinzufügen
    func addReise(ort: String, anreisedatum: Date?, abreisedatum: Date?, packliste: [String]) {
        guard let context = context else {
            errorMessage = "Datenbankverbindung fehlt!"
            return
        }
        
        // Neue Reise erstellen
        let defaultPacklisteStrings = packliste.isEmpty ? ["Reisepass", "Kleidung", "Zahnbürste"] : packliste
        let defaultPackliste = defaultPacklisteStrings.map { PacklisteItem(id: UUID(), name: $0) }
        let newReise = Reise(ort: ort, anreisedatum: anreisedatum, abreisedatum: abreisedatum, packliste: defaultPackliste)
        
        do {
            context.insert(newReise)
            try context.save()
            loadReisen()
        } catch {
            errorMessage = "Fehler beim Hinzufügen der Reise: \(error.localizedDescription)"
        }
    }
    
    // Methode: Reise löschen
    func deleteReise(_ reise: Reise) {
        guard let context = context else {
            errorMessage = "Datenbankverbindung fehlt!"
            return
        }
        
        do {
            context.delete(reise)
            try context.save()
            loadReisen()
        } catch {
            errorMessage = "Fehler beim Löschen der Reise: \(error.localizedDescription)"
        }
    }
    
    func loadReisen() {
        guard let context = context else {
            errorMessage = "Datenbankverbindung fehlt!"
            return
        }
        
        Task {
            do {
                let fetchDescriptor = FetchDescriptor<Reise>(
                    sortBy: [SortDescriptor(\.anreisedatum, order: .forward)]
                )
                let fetchedReisen = try await context.fetch(fetchDescriptor)
                DispatchQueue.main.async {
                    self.reisen = fetchedReisen
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Laden der Reisen: \(error.localizedDescription)"
                }
            }
        }
    }
}

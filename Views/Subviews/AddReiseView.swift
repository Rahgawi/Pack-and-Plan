//
//  AddReiseView.swift
//  Pack and Plan
//
//  Created by Rahgawi Rajakumaraswamy on 26.11.24.
//

import SwiftUI

struct AddReiseView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: ReiseViewModel
    @AppStorage("isDarkMode") private var isDarkMode = false // Dark Mode Zustand

    @State private var ort: String = ""
    @State private var anreisedatum: Date? = nil
    @State private var abreisedatum: Date? = nil

    var body: some View {
        ZStack {
            // Dynamischer Hintergrund
            if isDarkMode {
                Color("Dark")
                    .edgesIgnoringSafeArea(.all)
            } else {
                LinearGradient(
                    gradient: Gradient(colors: [Color("Background"), Color.white]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
            }

            Form {
                Section(header: Text("Reiseziel")) {
                    TextField("Ort eingeben", text: $ort)
                }

                Section(header: Text("Anreisedatum")) {
                    DatePicker(
                        "Wähle ein Datum",
                        selection: Binding(
                            get: { anreisedatum ?? Date() },
                            set: { anreisedatum = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(GraphicalDatePickerStyle())
                }

                Section(header: Text("Abreisedatum")) {
                    DatePicker(
                        "Wähle ein Datum",
                        selection: Binding(
                            get: { abreisedatum ?? Date() },
                            set: { abreisedatum = $0 }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(GraphicalDatePickerStyle())
                }

                Section {
                    Button(action: {
                        saveReise()
                        dismiss()
                    }) {
                        Text("Speichern")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundColor(.black)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color("AccentColor"))
                            )
                    }
                }
            }
            .navigationTitle("Reise hinzufügen")
            .navigationBarItems(trailing: Button("Abbrechen") {
                dismiss()
            })
        }
    }

    private func saveReise() {
        guard !ort.isEmpty else { return }
        viewModel.addReise(ort: ort, anreisedatum: anreisedatum, abreisedatum: abreisedatum, packliste: [])
    }
}


#Preview {
    AddReiseView()
        .environmentObject(ReiseViewModel(context: nil)) // Vorschau mit EnvironmentObject
}

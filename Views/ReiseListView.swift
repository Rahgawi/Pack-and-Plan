//
//  ReiseListView.swift
//  Reiseplaner
//
//  Created by Rahgawi Rajakumaraswamy on 25.11.24.
//
import SwiftUI
import SwiftData

struct ReiseListView: View {
    @Environment(\.modelContext) private var context
    @StateObject private var viewModel = ReiseViewModel(context: nil) // ViewModel für die Reisen
    @State private var isShowingAddView = false // State-Variable, um AddView zu öffnen
    @AppStorage("isDarkMode") private var isDarkMode = false // Dark Mode Zustand

    var body: some View {
        NavigationView {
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

                VStack {
                    if viewModel.reisen.isEmpty {
                        Text("Keine Reisen vorhanden.")
                            .foregroundColor(.gray)
                            .padding()
                            .font(.headline)
                    } else {
                        List {
                            ForEach(viewModel.reisen) { reise in
                                NavigationLink(destination: ReiseDetailView(reise: reise)
                                    .environmentObject(ReiseDetailViewModel(reise: reise, context: context))) {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(reise.ort)
                                            .font(.headline)
                                            .foregroundColor(Color("AccentColor")) // Akzentfarbe für den Titel
                                        if let anreise = reise.anreisedatum {
                                            Text("Anreise: \(anreise.formatted(date: .abbreviated, time: .omitted))")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                        if let abreise = reise.abreisedatum {
                                            Text("Abreise: \(abreise.formatted(date: .abbreviated, time: .omitted))")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.vertical, 5)
                                }
                            }
                            .onDelete { indexSet in
                                indexSet.forEach { index in
                                    let reise = viewModel.reisen[index]
                                    viewModel.deleteReise(reise)
                                }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                        .scrollContentBackground(.hidden) // Entfernt den Standard-Hintergrund der Liste
                    }
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("Reisen")
            .navigationBarItems(
                trailing: Button(action: {
                    isShowingAddView.toggle()
                }) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(Color("AccentColor")) // Grüner Button
                }
            )
            .sheet(isPresented: $isShowingAddView) {
                AddReiseView()
                    .environmentObject(viewModel)
            }
            .onAppear {
                viewModel.context = context
                viewModel.loadReisen()
            }
        }
        .accentColor(Color("AccentColor")) // Setze die globale Akzentfarbe
    }
}

#Preview {
    ReiseListView()
}

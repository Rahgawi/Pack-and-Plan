//
//  ReiseDetailView.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 26.11.24.
//
import SwiftUI
import SwiftData
import UserNotifications

struct ReiseDetailView: View {
    let reise: Reise
    @State private var newPacklisteItem: String = ""
    @State private var editedItemName: String = ""
    @State private var showingEditAlert = false
    @State private var editingIndex: Int?
    @State private var showAlert = false
    @State private var alertMessage = ""
    @AppStorage("isDarkMode") private var isDarkMode = false // Dark Mode Zustand
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @EnvironmentObject var viewModel: ReiseDetailViewModel
    @StateObject private var packlisteViewModel: PacklisteViewModel
    
    init(reise: Reise) {
        self.reise = reise
        _packlisteViewModel = StateObject(wrappedValue: PacklisteViewModel(reise: reise, context: nil))
    }
    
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
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    titelUndBasisInformationen
                    Divider()
                    packlisteSection
                    Divider()
                    wetterSection
                    Divider()
                    wetterTrendSection
                    Divider()
                    vorhersageSection
                }
                .padding()
            }
        }
        .onAppear {
            if notificationsEnabled {
                checkIfTravelIsSoon()
            }
        }
        .task {
            await viewModel.loadWeather(for: reise.ort)
            if notificationsEnabled {
                scheduleNotificationForTrip()
            }
        }        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Reise steht bevor!"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
        .navigationTitle("Reisedetails")
    }
    
    private var titelUndBasisInformationen: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(reise.ort)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color("AccentColor"))
            
            if let anreise = reise.anreisedatum {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.secondary)
                    Text("Anreisedatum: \(anreise.formatted(date: .abbreviated, time: .omitted))")
                        .foregroundColor(.secondary)
                }
            }
            
            if let abreise = reise.abreisedatum {
                HStack {
                    Image(systemName: "calendar.badge.minus")
                        .foregroundColor(.secondary)
                    Text("Abreisedatum: \(abreise.formatted(date: .abbreviated, time: .omitted))")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var packlisteSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Packliste")
                .font(.headline)
                .foregroundColor(Color("AccentColor"))
            
            HStack {
                TextField("Neuen Punkt hinzufügen", text: $newPacklisteItem)
                    .padding(8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(color: .gray.opacity(0.3), radius: 3, x: 0, y: 2)
                    .textFieldStyle(PlainTextFieldStyle())
                
                Button(action: {
                    DispatchQueue.main.async {
                        packlisteViewModel.addPacklisteItem(newPacklisteItem)
                        newPacklisteItem = ""
                    }
                }) {
                    Text("Hinzufügen")
                        .font(.subheadline)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(Color("AccentColor"))
                        .foregroundColor(.black)
                        .cornerRadius(8)
                }
            }
            
            if !packlisteViewModel.packliste.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(packlisteViewModel.packliste.indices, id: \.self) { index in
                        HStack {
                            Toggle(isOn: Binding(
                                get: {
                                    packlisteViewModel.checklistStatus[index]
                                },
                                set: { newValue in
                                    packlisteViewModel.checklistStatus[index] = newValue
                                }
                            )) {
                                Text(packlisteViewModel.packliste[index].name)
                                    .font(.subheadline)
                            }
                            .toggleStyle(CheckboxToggleStyle())
                            
                            Spacer()
                            
                            Button(action: {
                                editedItemName = packlisteViewModel.packliste[index].name
                                showingEditAlert = true
                                editingIndex = index
                            }) {
                                Image(systemName: "pencil")
                                    .foregroundColor(.blue)
                            }
                            
                            Button(action: {
                                packlisteViewModel.deletePacklisteItem(at: index)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
            }
        }
        .alert("Eintrag bearbeiten", isPresented: $showingEditAlert) {
            TextField("Neuer Name", text: $editedItemName)
            Button("Speichern") {
                if let index = editingIndex {
                    packlisteViewModel.editPacklisteItem(at: index, with: editedItemName)
                }
            }
            Button("Abbrechen", role: .cancel) {}
        }
    }
    
    private var wetterSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Aktuelles Wetter")
                .font(.headline)
                .foregroundColor(Color("AccentColor"))
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            } else {
                if let iconURL = viewModel.weatherIconURL {
                    AsyncImage(url: iconURL) { image in
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                    } placeholder: {
                        ProgressView()
                    }
                }
                Text("Temperatur: \(viewModel.temperature)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("Beschreibung: \(viewModel.description)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var wetterTrendSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Wettertrend")
                .font(.headline)
                .foregroundColor(Color("AccentColor"))
            Text(viewModel.weatherTrend)
                .font(.subheadline)
                .foregroundColor(.blue)
        }
    }
    
    private var vorhersageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("5-Tage Vorhersage")
                .font(.headline)
                .foregroundColor(Color("AccentColor"))
            
            ForEach(viewModel.dailySummary, id: \.date) { day in
                VStack(alignment: .leading) {
                    Text(day.date)
                        .font(.subheadline)
                        .fontWeight(.bold)
                    Text("Durchschnitt: \(day.avg)°C")
                        .font(.subheadline)
                    Text("Min: \(day.min)°C")
                        .font(.subheadline)
                    Text("Max: \(day.max)°C")
                        .font(.subheadline)
                }
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.8))
                .cornerRadius(8)
                .shadow(color: .gray.opacity(0.3), radius: 2, x: 0, y: 1)
            }
        }
    }
    
    private func checkIfTravelIsSoon() {
        guard let anreise = reise.anreisedatum else { return }
        let currentDate = Date()
        let timeInterval = anreise.timeIntervalSince(currentDate)
        
        if timeInterval < 3 * 24 * 60 * 60 {
            alertMessage = "Ihre Reise nach \(reise.ort) steht bald an!"
            showAlert = true
            scheduleLocalNotification()
        }
    }
    
    private func scheduleNotificationForTrip() {
        guard let anreise = reise.anreisedatum else { return }
        let timeInterval = anreise.timeIntervalSinceNow
        
        if timeInterval > 0 && timeInterval <= 86400 {
            let content = UNMutableNotificationContent()
            content.title = "Reiseerinnerung"
            content.body = "Deine Reise nach \(reise.ort) beginnt bald!"
            content.sound = .default
            
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Fehler beim Planen der Benachrichtigung: \(error.localizedDescription)")
                } else {
                    print("Benachrichtigung erfolgreich geplant!")
                }
            }
        }
    }
    
    private func scheduleLocalNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Reise steht bevor!"
        content.body = "Ihre Reise nach \(reise.ort) beginnt bald!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Fehler beim Hinzufügen der Benachrichtigung: \(error.localizedDescription)")
            } else {
                print("Benachrichtigung erfolgreich geplant!")
            }
        }
    }
}

struct ReiseDetailView_Previews: PreviewProvider {
    static var previews: some View {
        ReiseDetailView(reise: Reise(ort: "Berlin", anreisedatum: Date().addingTimeInterval(3600), abreisedatum: Date(), packliste: []))
            .environmentObject(ReiseDetailViewModel(reise: Reise(ort: "Berlin", anreisedatum: Date().addingTimeInterval(3600), abreisedatum: Date(), packliste: []), context: nil))
    }
}

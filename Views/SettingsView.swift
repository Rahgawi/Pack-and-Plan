//
//  SettingsView.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 28.11.24.
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false // Persistente Speicherung des Toggles

    var body: some View {
        NavigationView {
            ZStack {
                            // Hintergrund basierend auf dem Dark-/Light-Modus
                            if isDarkMode {
                                Color("Dark") // Farbe für den Dark-Modus
                                    .edgesIgnoringSafeArea(.all)
                            } else {
                                LinearGradient(
                                    gradient: Gradient(colors: [Color("Background"), Color.white]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .edgesIgnoringSafeArea(.all) // Gradient für den Light-Modus
                            }

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        SectionHeader(title: "Erscheinungsbild")
                        ToggleRow(label: "Dark Modus", isOn: $isDarkMode)

                        SectionHeader(title: "Benachrichtigungen")
                        ToggleRow(label: "Push-Benachrichtigungen aktivieren", isOn: $notificationsEnabled)
                    }
                    .padding()
                }
            }
            .navigationTitle("Einstellungen")
            .onChange(of: isDarkMode) { _ in
                updateAppearance()
            }
        }
    }

    private func updateAppearance() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.first?.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
        }
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.primary)
            .padding(.bottom, 8)
    }
}

struct ToggleRow: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(label)
                .font(.body)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding()
        .background(Color.white.opacity(0.8))
        .cornerRadius(8)
    }
}

#Preview {
    SettingsView()
}



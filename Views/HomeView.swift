//
//  HomeView.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 28.11.24.
//
import SwiftUI

struct HomeView: View {
    @State private var scaleEffect: CGFloat = 1.0
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        ZStack {
            // Dynamischer Hintergrund basierend auf dem Modus
            applyDynamicBackground()

            VStack(spacing: 20) {
                Spacer()

                // Bild mit Animation
                Image("Home")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 200)
                    .shadow(radius: 5)
                    .scaleEffect(scaleEffect) // Skalierungs-Effekt
                    .onAppear {
                        animateImage()
                    }

                // App-Name
                Text("Pack and Plan")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color("AccentColor")) // Akzentfarbe

                // Beschreibung
                Text("Dein perfekter Begleiter für die Reiseplanung")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                Spacer()
            }
            .padding()
        }
    }

    // Dynamischer Hintergrund basierend auf dem Modus
    private func applyDynamicBackground() -> some View {
        ZStack {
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
        }
    }

    // Bild-Animation
    private func animateImage() {
        withAnimation(
            Animation.easeInOut(duration: 1.5)
        ) {
            scaleEffect = 1.1 // Vergrößern
        }
        withAnimation(
            Animation.easeInOut(duration: 1.5).delay(1.5)
        ) {
            scaleEffect = 1.0 // Zurück zur Normalgröße
        }
    }
}

#Preview {
    HomeView()
}

//
//  DynamicBackground.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 29.11.24.
//

import SwiftUI

struct DynamicBackground: ViewModifier {
    @AppStorage("isDarkMode") private var isDarkMode = false

    func body(content: Content) -> some View {
        ZStack {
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
            content
        }
    }
}

extension View {
    func applyDynamicBackground() -> some View {
        self.modifier(DynamicBackground())
    }
}

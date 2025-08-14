//
//  Pack_and_PlanApp.swift
//  Pack and Plan
//
//  Created by Rahgawi Rajakumaraswamy on 25.11.24.
//

import SwiftUI
import SwiftData

@main
struct Pack_and_PlanApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
   
    var body: some Scene {
        WindowGroup {
            NavigatorView()
            .modelContainer(for: [Reise.self])
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
       
    }
}

//
//  TabView.swift
//  Pack and Plan
//
//  Created by Henry Wittke on 28.11.24.
//

import SwiftUI

struct NavigatorView: View {
    
    @State private var selection: Int = 0
    
    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house.fill", value: 0){
                HomeView()
            }
            Tab("Reisen", systemImage: "airplane", value: 1){
                ReiseListView()
            }
            Tab("Settings", systemImage: "gear", value: 2){
                SettingsView()
            }
        }.accentColor(Color("AccentColor").opacity(0.8))
    }
}
#Preview {
   NavigatorView()
}

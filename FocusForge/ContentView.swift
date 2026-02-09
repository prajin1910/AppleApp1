//
//  ContentView.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            FocusView()
                .tabItem {
                    Label("Focus", systemImage: "timer")
                }
            
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
}

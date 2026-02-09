//
//  FocusForgeApp.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//
//  ARCHITECTURE:
//  - SwiftUI + MVVM pattern
//  - Local persistence using UserDefaults
//  - Offline-first, no networking
//  - Three main screens: Home (Habits), Focus (Timer), Stats
//
//  FEATURES:
//  - Habit tracking with daily completion and streaks
//  - Pomodoro timer (25 minutes)
//  - Statistics and progress tracking
//  - Dark mode support
//  - Accessibility support

import SwiftUI

@main
struct FocusForgeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

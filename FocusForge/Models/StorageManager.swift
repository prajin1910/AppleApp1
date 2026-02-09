//
//  StorageManager.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import Foundation

/// Manages local persistence using UserDefaults
class StorageManager {
    static let shared = StorageManager()
    
    private let habitsKey = "focusforge_habits"
    private let focusStatsKey = "focusforge_focus_stats"
    
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {
        // Configure encoder/decoder for better date handling
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - Habits
    
    /// Saves habits to UserDefaults
    func saveHabits(_ habits: [Habit]) {
        do {
            let encoded = try encoder.encode(habits)
            UserDefaults.standard.set(encoded, forKey: habitsKey)
            UserDefaults.standard.synchronize() // Force write to disk
        } catch {
            print("❌ Failed to save habits: \(error.localizedDescription)")
        }
    }
    
    /// Loads habits from UserDefaults
    func loadHabits() -> [Habit] {
        guard let data = UserDefaults.standard.data(forKey: habitsKey) else {
            return []
        }
        
        do {
            let habits = try decoder.decode([Habit].self, from: data)
            // Sort by creation date (newest first)
            return habits.sorted { $0.createdDate > $1.createdDate }
        } catch {
            print("❌ Failed to load habits: \(error.localizedDescription)")
            return []
        }
    }
    
    // MARK: - Focus Stats
    
    /// Saves focus statistics to UserDefaults
    func saveFocusStats(_ stats: FocusStats) {
        do {
            let encoded = try encoder.encode(stats)
            UserDefaults.standard.set(encoded, forKey: focusStatsKey)
            UserDefaults.standard.synchronize() // Force write to disk
        } catch {
            print("❌ Failed to save focus stats: \(error.localizedDescription)")
        }
    }
    
    /// Loads focus statistics from UserDefaults
    func loadFocusStats() -> FocusStats {
        guard let data = UserDefaults.standard.data(forKey: focusStatsKey) else {
            return FocusStats()
        }
        
        do {
            let stats = try decoder.decode(FocusStats.self, from: data)
            return stats
        } catch {
            print("❌ Failed to load focus stats: \(error.localizedDescription)")
            return FocusStats()
        }
    }
    
    // MARK: - Utility
    
    /// Clears all stored data (useful for testing or reset)
    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: habitsKey)
        UserDefaults.standard.removeObject(forKey: focusStatsKey)
        UserDefaults.standard.synchronize()
    }
}

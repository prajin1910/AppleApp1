//
//  HabitViewModel.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import Foundation
import SwiftUI

@Observable
class HabitViewModel {
    var habits: [Habit] = []
    
    init() {
        loadHabits()
    }
    
    // MARK: - CRUD Operations
    
    /// Adds a new habit with validation
    func addHabit(name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate name
        guard !trimmedName.isEmpty else {
            print("⚠️ Cannot add habit with empty name")
            return
        }
        
        guard trimmedName.count <= 50 else {
            print("⚠️ Habit name too long (max 50 characters)")
            return
        }
        
        // Check for duplicates
        guard !habits.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) else {
            print("⚠️ Habit with this name already exists")
            return
        }
        
        let habit = Habit(name: trimmedName)
        habits.append(habit)
        saveHabits()
    }
    
    /// Updates a habit's name with validation
    func updateHabitName(_ habit: Habit, newName: String) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else {
            print("⚠️ Habit not found")
            return
        }
        
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            print("⚠️ Cannot update to empty name")
            return
        }
        
        guard trimmedName.count <= 50 else {
            print("⚠️ Habit name too long (max 50 characters)")
            return
        }
        
        habits[index].name = trimmedName
        saveHabits()
    }
    
    /// Deletes a specific habit
    func deleteHabit(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        saveHabits()
    }
    
    /// Deletes habits at specified offsets
    func deleteHabits(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
        saveHabits()
    }
    
    /// Toggles habit completion for today
    func toggleHabitCompletion(_ habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else {
            print("⚠️ Habit not found")
            return
        }
        
        let today = Date().dateString
        
        var completionDates = habits[index].completionDates
        
        if let existingIndex = completionDates.firstIndex(of: today) {
            // Remove completion for today
            completionDates.remove(at: existingIndex)
        } else {
            // Add completion for today
            completionDates.append(today)
        }
        
        // Update with sorted unique dates (optimized)
        habits[index].completionDates = Array(Set(completionDates)).sorted(by: >)
        
        saveHabits()
    }
    
    // MARK: - Computed Properties
    
    /// Count of habits completed today
    var completedTodayCount: Int {
        habits.filter { $0.isCompletedToday }.count
    }
    
    /// Completion percentage for today
    var todayCompletionPercentage: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedTodayCount) / Double(habits.count)
    }
    
    /// Longest current streak among all habits
    var longestStreak: Int {
        habits.map { $0.currentStreak }.max() ?? 0
    }
    
    /// Average streak across all habits
    var averageStreak: Double {
        guard !habits.isEmpty else { return 0 }
        let total = habits.reduce(0) { $0 + $1.currentStreak }
        return Double(total) / Double(habits.count)
    }
    
    // MARK: - Persistence
    
    private func saveHabits() {
        StorageManager.shared.saveHabits(habits)
    }
    
    private func loadHabits() {
        habits = StorageManager.shared.loadHabits()
    }
    
    /// Refreshes habits from storage (useful after app becomes active)
    func refresh() {
        loadHabits()
    }
}

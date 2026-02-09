//
//  Habit.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import Foundation

struct Habit: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var createdDate: Date
    var completionDates: [String] // Store dates as "yyyy-MM-dd" strings
    
    init(id: UUID = UUID(), name: String, createdDate: Date = Date(), completionDates: [String] = []) {
        self.id = id
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.createdDate = createdDate
        // Ensure dates are sorted in descending order and unique
        self.completionDates = Array(Set(completionDates)).sorted(by: >)
    }
    
    // Optimize SwiftUI diffing by comparing only IDs
    static func == (lhs: Habit, rhs: Habit) -> Bool {
        lhs.id == rhs.id
    }
    
    // Check if habit is completed today
    var isCompletedToday: Bool {
        let today = Date().dateString
        return completionDates.contains(today)
    }
    
    // Calculate current streak
    var currentStreak: Int {
        guard !completionDates.isEmpty else { return 0 }
        
        var streak = 0
        var date = Date()
        let calendar = Calendar.current
        
        // Normalize to start of day
        date = calendar.startOfDay(for: date)
        
        // Check if completed today or yesterday to have an active streak
        let today = date.dateString
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: date) else {
            return 0
        }
        let yesterdayString = yesterday.dateString
        
        // Streak must start from today or yesterday
        if !completionDates.contains(today) && !completionDates.contains(yesterdayString) {
            return 0 // Streak is broken
        }
        
        // Count consecutive days backwards from today
        var currentDate = date
        while true {
            let dateString = currentDate.dateString
            if completionDates.contains(dateString) {
                streak += 1
                guard let previousDay = calendar.date(byAdding: .day, value: -1, to: currentDate) else {
                    break
                }
                currentDate = previousDay
            } else {
                break
            }
        }
        
        return streak
    }
    
    // Calculate total completions
    var totalCompletions: Int {
        completionDates.count
    }
    
    // Get completion rate (percentage)
    var completionRate: Double {
        let calendar = Calendar.current
        let daysSinceCreation = calendar.dateComponents([.day], from: createdDate, to: Date()).day ?? 0
        
        guard daysSinceCreation > 0 else { return 0 }
        
        return Double(completionDates.count) / Double(daysSinceCreation + 1)
    }
}

// MARK: - Date Extension

extension Date {
    /// Returns date formatted as "yyyy-MM-dd" string
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: self)
    }
    
    /// Returns start of the current day
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}

//
//  FocusSession.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import Foundation

struct FocusSession: Identifiable, Codable, Equatable {
    let id: UUID
    var completedAt: Date
    var duration: TimeInterval // Duration in seconds
    
    init(id: UUID = UUID(), completedAt: Date = Date(), duration: TimeInterval = 1500) { // 25 minutes default
        self.id = id
        self.completedAt = completedAt
        self.duration = max(0, duration) // Ensure non-negative duration
    }
    
    // Optimize SwiftUI diffing by comparing only IDs
    static func == (lhs: FocusSession, rhs: FocusSession) -> Bool {
        lhs.id == rhs.id
    }
    
    // Formatted duration string
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        return "\(minutes) min"
    }
}

struct FocusStats: Codable {
    var completedSessions: [FocusSession]
    
    var totalSessions: Int {
        completedSessions.count
    }
    
    var totalFocusTime: TimeInterval {
        completedSessions.reduce(0) { $0 + $1.duration }
    }
    
    // Get sessions completed today
    func todaySessions() -> [FocusSession] {
        let calendar = Calendar.current
        return completedSessions.filter { session in
            calendar.isDateInToday(session.completedAt)
        }
    }
    
    // Get sessions for a specific date
    func sessions(on date: Date) -> [FocusSession] {
        let calendar = Calendar.current
        return completedSessions.filter { session in
            calendar.isDate(session.completedAt, inSameDayAs: date)
        }
    }
    
    // Get total sessions in the last 7 days
    func weekSessions() -> [FocusSession] {
        let calendar = Calendar.current
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) else {
            return []
        }
        return completedSessions.filter { session in
            session.completedAt >= weekAgo
        }
    }
    
    init(completedSessions: [FocusSession] = []) {
        // Sort sessions by date (newest first)
        self.completedSessions = completedSessions.sorted { $0.completedAt > $1.completedAt }
    }
}

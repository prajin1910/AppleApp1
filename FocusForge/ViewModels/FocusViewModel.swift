//
//  FocusViewModel.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import Foundation
import SwiftUI

@Observable
class FocusViewModel {
    var focusStats: FocusStats
    var timeRemaining: TimeInterval = 1500 // 25 minutes in seconds
    var isRunning: Bool = false
    var isPaused: Bool = false
    
    private var timer: Timer?
    private let pomodoroLength: TimeInterval = 1500 // 25 minutes
    
    init() {
        self.focusStats = StorageManager.shared.loadFocusStats()
    }
    
    // MARK: - Timer Control
    
    /// Starts the timer
    func startTimer() {
        guard !isRunning else { return }
        guard timeRemaining > 0 else { 
            timeRemaining = pomodoroLength
            return
        }
        
        isRunning = true
        isPaused = false
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.completeSession()
            }
        }
        
        // Ensure timer runs in common run loop mode
        if let timer = timer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    /// Pauses the timer
    func pauseTimer() {
        guard isRunning && !isPaused else { return }
        
        isPaused = true
        timer?.invalidate()
        timer = nil
    }
    
    /// Resumes the timer
    func resumeTimer() {
        guard isRunning && isPaused else { return }
        guard timeRemaining > 0 else {
            resetTimer()
            return
        }
        
        isPaused = false
        
        // Recreate timer without recursion
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.completeSession()
            }
        }
        
        // Ensure timer runs in common run loop mode
        if let timer = timer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    /// Resets the timer to initial state
    func resetTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        timeRemaining = pomodoroLength
    }
    
    /// Completes the current session
    private func completeSession() {
        // Ensure we're on the main thread for UI updates
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.completeSession()
            }
            return
        }
        
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        
        // Record completed session
        let session = FocusSession(completedAt: Date(), duration: pomodoroLength)
        focusStats.completedSessions.insert(session, at: 0) // Add to front
        
        // Keep only last 100 sessions to prevent data bloat
        if focusStats.completedSessions.count > 100 {
            focusStats.completedSessions = Array(focusStats.completedSessions.prefix(100))
        }
        
        StorageManager.shared.saveFocusStats(focusStats)
        
        // Reset timer for next session
        timeRemaining = pomodoroLength
    }
    
    // MARK: - Computed Properties
    
    /// Formatted time string (MM:SS)
    var formattedTime: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Progress from 0.0 to 1.0
    var progress: Double {
        guard pomodoroLength > 0 else { return 0 }
        return 1.0 - (timeRemaining / pomodoroLength)
    }
    
    /// Total number of completed sessions
    var totalSessions: Int {
        focusStats.totalSessions
    }
    
    /// Number of sessions completed today
    var todaySessions: Int {
        focusStats.todaySessions().count
    }
    
    /// Sessions completed this week
    var weekSessions: Int {
        focusStats.weekSessions().count
    }
    
    // MARK: - Lifecycle
    
    /// Refreshes stats from storage
    func refresh() {
        focusStats = StorageManager.shared.loadFocusStats()
    }
    
    /// Cleanup when view model is deallocated
    deinit {
        timer?.invalidate()
    }
}

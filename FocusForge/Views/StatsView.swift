//
//  StatsView.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import SwiftUI

struct StatsView: View {
    @State private var habitViewModel = HabitViewModel()
    @State private var focusViewModel = FocusViewModel()
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 24, pinnedViews: []) {
                    // Focus Statistics
                    focusStatsSection
                    
                    // Habit Statistics
                    habitStatsSection
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding()
            }
            .navigationTitle("Stats")
            .refreshable {
                habitViewModel.refresh()
                focusViewModel.refresh()
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    habitViewModel.refresh()
                    focusViewModel.refresh()
                }
            }
        }
    }
    
    // MARK: - Focus Statistics
    
    private var focusStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "timer")
                    .foregroundStyle(.blue)
                Text("Focus Sessions")
                    .font(.headline)
            }
            
            VStack(spacing: 12) {
                StatCard(
                    icon: "timer",
                    title: "Total Sessions",
                    value: "\(focusViewModel.totalSessions)",
                    color: .blue
                )
                
                StatCard(
                    icon: "clock.fill",
                    title: "Total Focus Time",
                    value: formatFocusTime(focusViewModel.focusStats.totalFocusTime),
                    color: .purple
                )
                
                StatCard(
                    icon: "calendar",
                    title: "Sessions Today",
                    value: "\(focusViewModel.todaySessions)",
                    color: .green
                )
                
                StatCard(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "This Week",
                    value: "\(focusViewModel.weekSessions)",
                    color: .orange
                )
            }
        }
    }
    
    // MARK: - Habit Statistics
    
    private var habitStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "checklist")
                    .foregroundStyle(.green)
                Text("Habits")
                    .font(.headline)
            }
            
            VStack(spacing: 12) {
                StatCard(
                    icon: "list.bullet",
                    title: "Total Habits",
                    value: "\(habitViewModel.habits.count)",
                    color: .orange
                )
                
                StatCard(
                    icon: "checkmark.circle.fill",
                    title: "Completed Today",
                    value: "\(completedTodayCount)/\(habitViewModel.habits.count)",
                    color: .green
                )
                
                StatCard(
                    icon: "flame.fill",
                    title: "Longest Streak",
                    value: longestStreak > 0 ? "\(longestStreak) days" : "No streak",
                    color: .red
                )
                
                StatCard(
                    icon: "chart.bar.fill",
                    title: "Average Streak",
                    value: String(format: "%.1f days", averageStreak),
                    color: .teal
                )
            }
        }
    }
    
    // MARK: - Recent Activity
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundStyle(.purple)
                Text("Recent Sessions")
                    .font(.headline)
            }
            
            if focusViewModel.focusStats.completedSessions.isEmpty {
                EmptyActivityView()
            } else {
                VStack(spacing: 8) {
                    ForEach(recentSessions) { session in
                        RecentSessionRow(session: session)
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var completedTodayCount: Int {
        habitViewModel.habits.filter { $0.isCompletedToday }.count
    }
    
    private var longestStreak: Int {
        habitViewModel.habits.map { $0.currentStreak }.max() ?? 0
    }
    
    private var averageStreak: Double {
        guard !habitViewModel.habits.isEmpty else { return 0 }
        let total = habitViewModel.habits.reduce(0) { $0 + $1.currentStreak }
        return Double(total) / Double(habitViewModel.habits.count)
    }
    
    private var recentSessions: [FocusSession] {
        Array(focusViewModel.focusStats.completedSessions.prefix(5))
    }
    
    // MARK: - Helper Functions
    
    private func formatFocusTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "0m"
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
        .drawingGroup() // Optimize rendering
    }
}

// MARK: - Recent Session Row

struct RecentSessionRow: View {
    let session: FocusSession
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Focus Session")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(formatDate(session.completedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text(session.formattedDuration)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Focus session completed \(formatDate(session.completedAt)), duration \(session.formattedDuration)")
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Empty Activity View

struct EmptyActivityView: View {
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "clock.badge.questionmark")
                    .font(.system(size: 40))
                    .foregroundStyle(.blue)
            }
            
            VStack(spacing: 8) {
                Text("No Sessions Yet")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("Complete your first focus session in the Focus tab to see your progress here")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Divider()
                .padding(.vertical, 8)
            
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                    Text("Pro Tip")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                }
                
                Text("Use 25-minute focus sessions to maintain deep concentration and boost productivity")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

#Preview {
    StatsView()
}


//
//  HomeView.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import SwiftUI

struct HomeView: View {
    @State private var viewModel = HabitViewModel()
    @State private var showingAddHabit = false
    @State private var showingEditHabit = false
    @State private var newHabitName = ""
    @State private var habitToEdit: Habit?
    @State private var editHabitName = ""
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.habits.isEmpty {
                    emptyStateView
                } else {
                    habitListView
                }
            }
            .navigationTitle("Habits")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddHabit = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add new habit")
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                addHabitSheet
            }
            .sheet(isPresented: $showingEditHabit) {
                editHabitSheet
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    viewModel.refresh()
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist")
                .font(.system(size: 70))
                .foregroundStyle(.blue.gradient)
                .symbolEffect(.bounce, options: .repeat(1).speed(0.5))
            
            Text("No Habits Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Build better habits, one day at a time")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                HapticManager.impact(style: .medium)
                showingAddHabit = true
            } label: {
                Label("Create Your First Habit", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .padding(.top, 8)
            .accessibilityLabel("Create your first habit")
        }
        .padding()
    }
    
    // MARK: - Habit List
    
    private var habitListView: some View {
        VStack(spacing: 0) {
            // Completion Summary
            if !viewModel.habits.isEmpty {
                completionSummary
                    .padding()
                    .background(Color(.systemGray6))
            }
            
            List {
                ForEach(sortedHabits) { habit in
                    HabitRowView(habit: habit) {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            viewModel.toggleHabitCompletion(habit)
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            HapticManager.impact(style: .medium)
                            withAnimation {
                                viewModel.deleteHabit(habit)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash.fill")
                        }
                        
                        Button {
                            HapticManager.impact(style: .light)
                            habitToEdit = habit
                            editHabitName = habit.name
                            showingEditHabit = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
    
    private var sortedHabits: [Habit] {
        // Show incomplete habits first, then completed ones
        viewModel.habits.sorted { habit1, habit2 in
            if habit1.isCompletedToday == habit2.isCompletedToday {
                return habit1.createdDate > habit2.createdDate
            }
            return !habit1.isCompletedToday && habit2.isCompletedToday
        }
    }
    
    // MARK: - Completion Summary
    
    private var completionSummary: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Progress")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("\(completedCount) of \(viewModel.habits.count) completed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            ZStack {
                Circle()
                    .stroke(Color(.systemGray4), lineWidth: 8)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: completionPercentage)
                    .stroke(
                        LinearGradient(
                            colors: [.green, .green.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.4), value: completionPercentage)
                
                Text("\(Int(completionPercentage * 100))%")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: completionPercentage)
            }
            .accessibilityLabel("\(Int(completionPercentage * 100)) percent complete")
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var completedCount: Int {
        viewModel.habits.filter { $0.isCompletedToday }.count
    }
    
    private var completionPercentage: Double {
        guard !viewModel.habits.isEmpty else { return 0 }
        return Double(completedCount) / Double(viewModel.habits.count)
    }
    
    // MARK: - Add Habit Sheet
    
    private var addHabitSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $newHabitName)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit {
                            addHabit()
                        }
                } header: {
                    Text("Name")
                } footer: {
                    Text("Create a habit you want to track daily (max 50 characters)")
                }
                
                Section {
                    Button("Add Habit") {
                        addHabit()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(newHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        newHabitName = ""
                        showingAddHabit = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .interactiveDismissDisabled(false)
    }
    
    private func addHabit() {
        let trimmed = newHabitName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        viewModel.addHabit(name: trimmed)
        newHabitName = ""
        showingAddHabit = false
        
        // Haptic feedback
        HapticManager.notification(type: .success)
    }
    
    // MARK: - Edit Habit Sheet
    
    private var editHabitSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $editHabitName)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit {
                            saveEditedHabit()
                        }
                } header: {
                    Text("Name")
                }
                
                Section {
                    Button("Save Changes") {
                        saveEditedHabit()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(editHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        editHabitName = ""
                        habitToEdit = nil
                        showingEditHabit = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .interactiveDismissDisabled(false)
    }
    
    private func saveEditedHabit() {
        let trimmed = editHabitName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let habit = habitToEdit else { return }
        
        viewModel.updateHabitName(habit, newName: trimmed)
        editHabitName = ""
        habitToEdit = nil
        showingEditHabit = false
        
        // Haptic feedback
        HapticManager.notification(type: .success)
    }
}

// MARK: - Habit Row

struct HabitRowView: View {
    let habit: Habit
    let onToggle: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Completion Button
            Button(action: {
                // Haptic feedback
                HapticManager.impact(style: .light)
                
                // Animation
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    isPressed = true
                }
                
                onToggle()
                
                // Reset animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                        isPressed = false
                    }
                }
            }) {
                ZStack {
                    Circle()
                        .fill(habit.isCompletedToday ? Color.green.opacity(0.1) : Color.clear)
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 28))
                        .foregroundStyle(habit.isCompletedToday ? .green : .secondary)
                        .scaleEffect(isPressed ? 1.2 : 1.0)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(habit.isCompletedToday ? "Mark as incomplete" : "Mark as complete")
            
            // Habit Info
            VStack(alignment: .leading, spacing: 6) {
                Text(habit.name)
                    .font(.headline)
                    .strikethrough(habit.isCompletedToday, color: .secondary)
                    .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)
                    .animation(.easeInOut(duration: 0.2), value: habit.isCompletedToday)
                
                if habit.currentStreak > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        Text("\(habit.currentStreak) day\(habit.currentStreak == 1 ? "" : "s") streak")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Start your streak today!")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .italic()
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

#Preview {
    HomeView()
}

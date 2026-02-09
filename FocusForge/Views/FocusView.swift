//
//  FocusView.swift
//  FocusForge
//
//  Created by EDRIK BENO on 09/02/26.
//

import SwiftUI

struct FocusView: View {
    @State private var viewModel = FocusViewModel()
    @State private var showCompletionAlert = false
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                // Session Stats
                sessionStatsView
                    .padding(.top)
                
                Spacer()
                
                // Timer Display
                timerView
                
                Spacer()
                
                // Control Buttons
                controlButtons
                
                Spacer()
            }
            .padding()
            .navigationTitle("Focus")
            .alert("Session Complete! 🎉", isPresented: $showCompletionAlert) {
                Button("Great!", role: .cancel) { }
            } message: {
                Text("You've completed a 25-minute focus session. Keep up the great work!")
            }
            .onChange(of: viewModel.totalSessions) { oldValue, newValue in
                if newValue > oldValue {
                    // Session just completed
                    HapticManager.notification(type: .success)
                    showCompletionAlert = true
                }
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    viewModel.refresh()
                }
            }
        }
    }
    
    // MARK: - Session Stats
    
    private var sessionStatsView: some View {
        HStack(spacing: 40) {
            VStack(spacing: 8) {
                Text("\(viewModel.todaySessions)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.blue)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: viewModel.todaySessions)
                
                Text("Today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(16)
            
            VStack(spacing: 8) {
                Text("\(viewModel.totalSessions)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: viewModel.totalSessions)
                
                Text("Total")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green.opacity(0.1))
            .cornerRadius(16)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.todaySessions) sessions today, \(viewModel.totalSessions) total sessions")
    }
    
    // MARK: - Timer Display
    
    private var timerView: some View {
        ZStack {
            // Background Circle
            Circle()
                .stroke(Color(.systemGray5), lineWidth: 20)
            
            // Progress Circle with Gradient
            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(
                    viewModel.isRunning ?
                    LinearGradient(
                        colors: [.blue, .blue.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [.gray, .gray.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(
                    viewModel.isRunning && !viewModel.isPaused ? 
                        .linear(duration: 1.0) : .easeInOut(duration: 0.3),
                    value: viewModel.progress
                )
            
            // Time Text
            VStack(spacing: 12) {
                Text(viewModel.formattedTime)
                    .font(.system(size: 68, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(viewModel.isRunning ? .primary : .secondary)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: viewModel.formattedTime)
                
                if viewModel.isRunning {
                    HStack(spacing: 6) {
                        Image(systemName: viewModel.isPaused ? "pause.circle.fill" : "play.circle.fill")
                            .font(.caption)
                        Text(viewModel.isPaused ? "Paused" : "Focus Time")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(.secondary)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .frame(width: 300, height: 300)
        .drawingGroup() // Optimize rendering
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Timer: \(viewModel.formattedTime)")
        .accessibilityValue(viewModel.isRunning ? (viewModel.isPaused ? "Paused" : "Running") : "Stopped")
    }
    
    // MARK: - Control Buttons
    
    private var controlButtons: some View {
        HStack(spacing: 16) {
            if !viewModel.isRunning {
                // Start Button
                Button {
                    HapticManager.impact(style: .medium)
                    viewModel.startTimer()
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(14)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .accessibilityLabel("Start focus session")
            } else {
                // Pause/Resume Button
                Button {
                    HapticManager.impact(style: .light)
                    
                    if viewModel.isPaused {
                        viewModel.resumeTimer()
                    } else {
                        viewModel.pauseTimer()
                    }
                } label: {
                    Label(viewModel.isPaused ? "Resume" : "Pause", 
                          systemImage: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.orange, .orange.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(14)
                        .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .accessibilityLabel(viewModel.isPaused ? "Resume timer" : "Pause timer")
                
                // Reset Button
                Button {
                    HapticManager.impact(style: .medium)
                    viewModel.resetTimer()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.red, .red.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .cornerRadius(14)
                        .shadow(color: .red.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .accessibilityLabel("Reset timer")
            }
        }
        .padding(.horizontal)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isRunning)
    }
}

#Preview {
    FocusView()
}

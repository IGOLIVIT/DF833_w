//
//  StatisticsView.swift
//  DF833_w
//

import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Main Stats Grid
                    mainStatsSection
                        .fadeSlideIn(delay: 0.1)
                    
                    // Consistency Streak
                    streakSection
                        .fadeSlideIn(delay: 0.2)
                    
                    // Weekly Activity
                    weeklyActivitySection
                        .fadeSlideIn(delay: 0.3)
                    
                    // This Week Details
                    thisWeekSection
                        .fadeSlideIn(delay: 0.4)
                    
                    // Settings
                    settingsSection
                        .fadeSlideIn(delay: 0.5)
                    
                    Spacer(minLength: 32)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.appTextPrimary)
                }
            }
        }
        .alert("Reset All Progress?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                viewModel.resetAllProgress()
            }
        } message: {
            Text("This will clear all your tasks, reflections, and statistics. This action cannot be undone.")
        }
    }
    
    // MARK: - Main Stats Section
    private var mainStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Your Progress")
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                StatCard(
                    icon: "clock.fill",
                    value: formattedTimeStructured,
                    label: "Time Structured",
                    color: .appAccentPrimary
                )
                
                StatCard(
                    icon: "checkmark.square.fill",
                    value: "\(viewModel.statistics.completedPriorityBlocks)",
                    label: "Completed Blocks",
                    color: .appAccentSecondary
                )
            }
        }
    }
    
    private var formattedTimeStructured: String {
        let hours = viewModel.statistics.totalTimeStructured / 60
        let minutes = viewModel.statistics.totalTimeStructured % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // MARK: - Streak Section
    private var streakSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Consistency")
            
            CardView {
                HStack(spacing: 20) {
                    // Streak visualization
                    ZStack {
                        Circle()
                            .stroke(Color.appDividerColor, lineWidth: 6)
                            .frame(width: 90, height: 90)
                        
                        Circle()
                            .trim(from: 0, to: min(1, Double(viewModel.statistics.consistencyStreak) / 7.0))
                            .stroke(
                                Color.appAccentSecondary,
                                style: StrokeStyle(lineWidth: 6, lineCap: .round)
                            )
                            .frame(width: 90, height: 90)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 2) {
                            Text("\(viewModel.statistics.consistencyStreak)")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.appTextPrimary)
                            
                            Text("days")
                                .font(.system(size: 11))
                                .foregroundColor(.appTextMuted)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Streak")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.appTextPrimary)
                        
                        Text(streakMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.appTextSecondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        if viewModel.statistics.consistencyStreak >= 7 {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appAccentSecondary)
                                
                                Text("Full week achieved!")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.appAccentSecondary)
                            }
                        }
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    private var streakMessage: String {
        let streak = viewModel.statistics.consistencyStreak
        if streak == 0 {
            return "Start planning to build your streak."
        } else if streak == 1 {
            return "Great start! Keep going tomorrow."
        } else if streak < 7 {
            return "You're building momentum. \(7 - streak) more days to a full week!"
        } else {
            return "Outstanding consistency! Your structure is becoming a habit."
        }
    }
    
    // MARK: - Weekly Activity Section
    private var weeklyActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Weekly Activity")
            
            CardView {
                VStack(spacing: 16) {
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                            ActivityBar(dayPlan: dayPlan)
                        }
                    }
                    .frame(height: 100)
                    
                    // Completion rate
                    HStack {
                        Text("Completion Rate")
                            .font(.system(size: 13))
                            .foregroundColor(.appTextMuted)
                        
                        Spacer()
                        
                        Text("\(Int(viewModel.weekProgress * 100))%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.appAccentPrimary)
                    }
                    
                    ProgressBarView(progress: viewModel.weekProgress)
                }
            }
        }
    }
    
    // MARK: - This Week Section
    private var thisWeekSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "This Week")
            
            CardView {
                VStack(spacing: 16) {
                    WeekStatRow(
                        icon: "calendar.badge.plus",
                        label: "Tasks Created",
                        value: "\(viewModel.currentWeekPlan.totalTasks)"
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    WeekStatRow(
                        icon: "checkmark.circle",
                        label: "Tasks Completed",
                        value: "\(viewModel.currentWeekPlan.completedTasks)"
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    WeekStatRow(
                        icon: "exclamationmark.triangle",
                        label: "High Priority Tasks",
                        value: "\(totalHighPriorityTasks)"
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    WeekStatRow(
                        icon: "text.bubble",
                        label: "Reflections Completed",
                        value: "\(viewModel.currentWeekPlan.reflectionsCompleted) / 7"
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    WeekStatRow(
                        icon: "bolt.fill",
                        label: "Total Energy Planned",
                        value: "\(totalWeekEnergy)"
                    )
                }
            }
        }
    }
    
    private var totalHighPriorityTasks: Int {
        viewModel.currentWeekPlan.dayPlans.reduce(0) { $0 + $1.highPriorityCount }
    }
    
    private var totalWeekEnergy: Int {
        viewModel.currentWeekPlan.dayPlans.reduce(0) { $0 + $1.totalEnergyCost }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Settings")
            
            Button(action: { showResetConfirmation = true }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 18))
                        .foregroundColor(.red)
                    
                    Text("Reset All Progress")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.red)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(.appTextMuted)
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )
            }
            .buttonStyle(CardButtonStyle())
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(.appTextMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.appCardBackground)
        )
    }
}

// MARK: - Activity Bar
struct ActivityBar: View {
    let dayPlan: DayPlan
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.appDividerColor)
                    .frame(maxWidth: .infinity)
                
                if dayPlan.totalTasks > 0 {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(completionColor)
                        .frame(maxWidth: .infinity, maxHeight: barHeight)
                }
            }
            
            Text(dayPlan.date.formatted(.dateTime.weekday(.narrow)))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Calendar.current.isDateInToday(dayPlan.date) ? .appAccentPrimary : .appTextMuted)
        }
    }
    
    private var barHeight: CGFloat {
        guard dayPlan.totalTasks > 0 else { return 4 }
        let ratio = CGFloat(dayPlan.completedTasks) / CGFloat(dayPlan.totalTasks)
        return max(8, 80 * ratio)
    }
    
    private var completionColor: Color {
        guard dayPlan.totalTasks > 0 else { return .appDividerColor }
        let ratio = Double(dayPlan.completedTasks) / Double(dayPlan.totalTasks)
        
        if ratio >= 1.0 {
            return .appAccentSecondary
        } else if ratio >= 0.5 {
            return .appAccentPrimary
        } else {
            return .orange
        }
    }
}

// MARK: - Week Stat Row
struct WeekStatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.appAccentPrimary)
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.appTextSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.appTextPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        StatisticsView()
            .environmentObject(AppViewModel())
    }
}

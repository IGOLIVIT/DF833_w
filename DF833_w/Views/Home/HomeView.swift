//
//  HomeView.swift
//  DF833_w
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showDailyPlanner = false
    @State private var showWeeklyPlanner = false
    @State private var showReflection = false
    @State private var showStatistics = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appPrimaryBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Date Header
                        dateHeader
                            .fadeSlideIn(delay: 0.1)
                        
                        // Today's Focus Section
                        todaysFocusSection
                            .fadeSlideIn(delay: 0.2)
                        
                        // Energy Level Indicator
                        energySection
                            .fadeSlideIn(delay: 0.3)
                        
                        // Week Progress
                        weekProgressSection
                            .fadeSlideIn(delay: 0.4)
                        
                        // Suggestions
                        if !viewModel.learningSuggestions.isEmpty {
                            suggestionsSection
                                .fadeSlideIn(delay: 0.5)
                        }
                        
                        // Action Buttons
                        actionButtons
                            .fadeSlideIn(delay: 0.6)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationDestination(isPresented: $showDailyPlanner) {
                DailyPlannerView()
            }
            .navigationDestination(isPresented: $showWeeklyPlanner) {
                WeeklyPlannerView()
            }
            .navigationDestination(isPresented: $showReflection) {
                ReflectionView()
            }
            .navigationDestination(isPresented: $showStatistics) {
                StatisticsView()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showStatistics = true }) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
        }
    }
    
    // MARK: - Date Header
    private var dateHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide)))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appAccentPrimary)
            
            Text(Date().formatted(.dateTime.month(.wide).day()))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.appTextPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Today's Focus Section
    private var todaysFocusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Focus", subtitle: "Your priority tasks")
            
            if viewModel.todayFocusTasks.isEmpty {
                CardView {
                    VStack(spacing: 12) {
                        Image(systemName: "target")
                            .font(.system(size: 32))
                            .foregroundColor(.appTextMuted)
                        
                        Text("No focus tasks yet")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.appTextSecondary)
                        
                        Text("Plan your day to add priority tasks")
                            .font(.system(size: 14))
                            .foregroundColor(.appTextMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.todayFocusTasks) { task in
                        FocusTaskCard(task: task) {
                            viewModel.toggleTaskCompletion(task)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Energy Section
    private var energySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Energy Level")
            
            HStack(spacing: 12) {
                ForEach(EnergyLevel.allCases, id: \.self) { level in
                    EnergyLevelButton(
                        level: level,
                        isSelected: viewModel.todayPlan.energyLevel == level
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.setEnergyLevel(level)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Week Progress Section
    private var weekProgressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                title: "This Week",
                subtitle: "\(viewModel.currentWeekPlan.completedTasks) of \(viewModel.currentWeekPlan.totalTasks) tasks completed"
            )
            
            CardView {
                VStack(spacing: 16) {
                    ProgressBarView(progress: viewModel.weekProgress)
                    
                    HStack(spacing: 0) {
                        ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                            WeekDayIndicator(dayPlan: dayPlan, isToday: Calendar.current.isDateInToday(dayPlan.date))
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Suggestions Section
    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Insights")
            
            VStack(spacing: 8) {
                ForEach(viewModel.learningSuggestions.prefix(2)) { suggestion in
                    SuggestionCard(suggestion: suggestion)
                }
            }
        }
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { showDailyPlanner = true }) {
                HStack {
                    Image(systemName: "calendar.day.timeline.left")
                        .font(.system(size: 18))
                    Text("Plan Today")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            
            HStack(spacing: 12) {
                Button(action: { showWeeklyPlanner = true }) {
                    HStack {
                        Image(systemName: "calendar")
                            .font(.system(size: 16))
                        Text("Review Week")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                
                Button(action: { showReflection = true }) {
                    HStack {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 16))
                        Text("Reflect")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

// MARK: - Focus Task Card
struct FocusTaskCard: View {
    let task: DayTask
    let onToggle: () -> Void
    
    var body: some View {
        CardView {
            HStack(spacing: 16) {
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .stroke(task.isCompleted ? Color.appAccentSecondary : Color.appDividerColor, lineWidth: 2)
                            .frame(width: 28, height: 28)
                        
                        if task.isCompleted {
                            Circle()
                                .fill(Color.appAccentSecondary)
                                .frame(width: 28, height: 28)
                            
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.appPrimaryBackground)
                        }
                    }
                }
                .buttonStyle(CardButtonStyle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(task.isCompleted ? .appTextMuted : .appTextPrimary)
                        .strikethrough(task.isCompleted, color: .appTextMuted)
                    
                    HStack(spacing: 8) {
                        Image(systemName: task.timeBlock.icon)
                            .font(.system(size: 12))
                            .foregroundColor(.appTextMuted)
                        
                        Text(task.timeBlock.rawValue)
                            .font(.system(size: 12))
                            .foregroundColor(.appTextMuted)
                    }
                }
                
                Spacer()
                
                PriorityBadge(priority: task.priority)
            }
        }
    }
}

// MARK: - Energy Level Button
struct EnergyLevelButton: View {
    let level: EnergyLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: level.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? energyColor : .appTextMuted)
                
                Text(level.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .appTextPrimary : .appTextMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? energyColor.opacity(0.15) : Color.appCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? energyColor.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(CardButtonStyle())
    }
    
    private var energyColor: Color {
        switch level {
        case .low: return .orange
        case .medium: return .appAccentSecondary
        case .high: return .appAccentPrimary
        }
    }
}

// MARK: - Week Day Indicator
struct WeekDayIndicator: View {
    let dayPlan: DayPlan
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            Text(dayName)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(isToday ? .appAccentPrimary : .appTextMuted)
            
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var dayName: String {
        dayPlan.date.formatted(.dateTime.weekday(.narrow))
    }
    
    private var statusColor: Color {
        if dayPlan.tasks.isEmpty {
            return .appDividerColor
        } else if dayPlan.completedTasks == dayPlan.totalTasks {
            return .appAccentSecondary
        } else if dayPlan.completedTasks > 0 {
            return .appAccentPrimary
        } else {
            return .appTextMuted
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(AppViewModel())
}

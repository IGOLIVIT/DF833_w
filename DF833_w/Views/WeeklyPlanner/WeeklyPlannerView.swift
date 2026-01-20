//
//  WeeklyPlannerView.swift
//  DF833_w
//

import SwiftUI

struct WeeklyPlannerView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDay: DayPlan?
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Week Overview Header
                    weekOverviewHeader
                        .fadeSlideIn(delay: 0.1)
                    
                    // Load Distribution Chart
                    loadDistributionSection
                        .fadeSlideIn(delay: 0.2)
                    
                    // Daily Breakdown
                    dailyBreakdownSection
                        .fadeSlideIn(delay: 0.3)
                    
                    // Suggestions
                    if !viewModel.currentWeekPlan.overloadedDays.isEmpty {
                        suggestionsSection
                            .fadeSlideIn(delay: 0.4)
                    }
                    
                    // Week Summary
                    weekSummarySection
                        .fadeSlideIn(delay: 0.5)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Weekly Overview")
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
        .sheet(item: $selectedDay) { dayPlan in
            DayDetailSheet(dayPlan: dayPlan)
        }
    }
    
    // MARK: - Week Overview Header
    private var weekOverviewHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(weekDateRange)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appAccentPrimary)
            
            HStack(spacing: 24) {
                StatBox(
                    value: "\(viewModel.currentWeekPlan.totalTasks)",
                    label: "Total Tasks",
                    color: .appTextPrimary
                )
                
                StatBox(
                    value: "\(viewModel.currentWeekPlan.completedTasks)",
                    label: "Completed",
                    color: .appAccentSecondary
                )
                
                StatBox(
                    value: "\(viewModel.currentWeekPlan.overloadedDays.count)",
                    label: "Overloaded",
                    color: viewModel.currentWeekPlan.overloadedDays.isEmpty ? .appTextMuted : .orange
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var weekDateRange: String {
        let startDate = viewModel.currentWeekPlan.weekStartDate
        let endDate = Calendar.current.date(byAdding: .day, value: 6, to: startDate) ?? startDate
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
    
    // MARK: - Load Distribution Section
    private var loadDistributionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Load Distribution", subtitle: "Energy allocation across the week")
            
            CardView {
                VStack(spacing: 16) {
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                            LoadBar(dayPlan: dayPlan, maxEnergy: maxWeekEnergy)
                        }
                    }
                    .frame(height: 120)
                    
                    // Legend
                    HStack(spacing: 16) {
                        LegendItem(color: .appAccentSecondary, label: "Balanced")
                        LegendItem(color: .appAccentPrimary, label: "Moderate")
                        LegendItem(color: .orange, label: "Heavy")
                    }
                    .font(.system(size: 11))
                }
            }
        }
    }
    
    private var maxWeekEnergy: Int {
        viewModel.currentWeekPlan.dayPlans.map { $0.totalEnergyCost }.max() ?? 1
    }
    
    // MARK: - Daily Breakdown Section
    private var dailyBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Daily Breakdown")
            
            VStack(spacing: 10) {
                ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                    DayOverviewCard(dayPlan: dayPlan, isToday: Calendar.current.isDateInToday(dayPlan.date)) {
                        selectedDay = dayPlan
                    }
                }
            }
        }
    }
    
    // MARK: - Suggestions Section
    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Recommendations")
            
            VStack(spacing: 8) {
                ForEach(viewModel.currentWeekPlan.overloadedDays) { dayPlan in
                    let dayName = dayPlan.date.formatted(.dateTime.weekday(.wide))
                    SuggestionCard(suggestion: LearningSuggestion(
                        message: "\(dayName) has \(dayPlan.highPriorityCount) high-priority tasks and \(dayPlan.totalEnergyCost) energy cost. Consider redistributing to lighter days.",
                        type: .warning
                    ))
                }
            }
        }
    }
    
    // MARK: - Week Summary Section
    private var weekSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Week Summary")
            
            CardView {
                VStack(spacing: 20) {
                    // Progress
                    VStack(spacing: 8) {
                        HStack {
                            Text("Overall Progress")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            Spacer()
                            
                            Text("\(Int(viewModel.weekProgress * 100))%")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.appAccentPrimary)
                        }
                        
                        ProgressBarView(progress: viewModel.weekProgress, height: 10)
                    }
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    // Reflections
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Reflections")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            Text("\(viewModel.currentWeekPlan.reflectionsCompleted) of 7 days")
                                .font(.system(size: 13))
                                .foregroundColor(.appTextMuted)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            ForEach(0..<7, id: \.self) { index in
                                Circle()
                                    .fill(index < viewModel.currentWeekPlan.reflectionsCompleted ? Color.appAccentSecondary : Color.appDividerColor)
                                    .frame(width: 10, height: 10)
                            }
                        }
                    }
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    // Balance Indicator
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Balance Score")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            Text(balanceDescription)
                                .font(.system(size: 13))
                                .foregroundColor(.appTextMuted)
                        }
                        
                        Spacer()
                        
                        Text(balanceScore)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(balanceColor)
                    }
                }
            }
        }
    }
    
    private var balanceScore: String {
        let overloadedCount = viewModel.currentWeekPlan.overloadedDays.count
        if overloadedCount == 0 {
            return "A"
        } else if overloadedCount <= 2 {
            return "B"
        } else if overloadedCount <= 4 {
            return "C"
        } else {
            return "D"
        }
    }
    
    private var balanceColor: Color {
        switch balanceScore {
        case "A": return .appAccentSecondary
        case "B": return .appAccentPrimary
        case "C": return .orange
        default: return .red
        }
    }
    
    private var balanceDescription: String {
        switch balanceScore {
        case "A": return "Well balanced week"
        case "B": return "Minor adjustments needed"
        case "C": return "Consider redistributing"
        default: return "Heavy week ahead"
        }
    }
}

// MARK: - Stat Box
struct StatBox: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.appTextMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Load Bar
struct LoadBar: View {
    let dayPlan: DayPlan
    let maxEnergy: Int
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.appDividerColor)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(barColor)
                    .frame(height: barHeight)
            }
            .frame(maxWidth: .infinity)
            
            Text(dayPlan.date.formatted(.dateTime.weekday(.narrow)))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Calendar.current.isDateInToday(dayPlan.date) ? .appAccentPrimary : .appTextMuted)
        }
    }
    
    private var barHeight: CGFloat {
        guard maxEnergy > 0 else { return 0 }
        let ratio = CGFloat(dayPlan.totalEnergyCost) / CGFloat(maxEnergy)
        return max(4, 100 * ratio)
    }
    
    private var barColor: Color {
        if dayPlan.isOverloaded {
            return .orange
        } else if dayPlan.totalEnergyCost > 6 {
            return .appAccentPrimary
        } else {
            return .appAccentSecondary
        }
    }
}

// MARK: - Legend Item
struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(label)
                .foregroundColor(.appTextMuted)
        }
    }
}

// MARK: - Day Overview Card
struct DayOverviewCard: View {
    let dayPlan: DayPlan
    let isToday: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Day indicator
                VStack(spacing: 2) {
                    Text(dayPlan.date.formatted(.dateTime.weekday(.abbreviated)))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isToday ? .appAccentPrimary : .appTextMuted)
                    
                    Text(dayPlan.date.formatted(.dateTime.day()))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(isToday ? .appTextPrimary : .appTextSecondary)
                }
                .frame(width: 44)
                
                // Task summary
                VStack(alignment: .leading, spacing: 4) {
                    if dayPlan.tasks.isEmpty {
                        Text("No tasks planned")
                            .font(.system(size: 14))
                            .foregroundColor(.appTextMuted)
                    } else {
                        Text("\(dayPlan.totalTasks) tasks • \(dayPlan.completedTasks) completed")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.appTextPrimary)
                        
                        HStack(spacing: 12) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.appAccentPrimary)
                                    .frame(width: 6, height: 6)
                                Text("\(dayPlan.highPriorityCount) high")
                                    .font(.system(size: 12))
                                    .foregroundColor(.appTextMuted)
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 10))
                                Text("\(dayPlan.totalEnergyCost) energy")
                                    .font(.system(size: 12))
                            }
                            .foregroundColor(.appTextMuted)
                        }
                    }
                }
                
                Spacer()
                
                // Status indicator
                if dayPlan.isOverloaded {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.orange)
                } else if dayPlan.completedTasks == dayPlan.totalTasks && !dayPlan.tasks.isEmpty {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.appAccentSecondary)
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextMuted)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isToday ? Color.appAccentPrimary.opacity(0.1) : Color.appCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isToday ? Color.appAccentPrimary.opacity(0.3) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Day Detail Sheet
struct DayDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let dayPlan: DayPlan
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appPrimaryBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text(dayPlan.date.formatted(.dateTime.weekday(.wide)))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.appTextPrimary)
                            
                            Text(dayPlan.date.formatted(.dateTime.month(.wide).day()))
                                .font(.system(size: 16))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(.top, 8)
                        
                        // Energy Level
                        EnergyIndicator(level: dayPlan.energyLevel)
                        
                        // Tasks by Time Block
                        ForEach(TimeBlock.allCases, id: \.self) { block in
                            let tasks = dayPlan.tasks(for: block)
                            if !tasks.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: block.icon)
                                            .font(.system(size: 14))
                                            .foregroundColor(.appTextMuted)
                                        
                                        Text(block.rawValue)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.appTextSecondary)
                                    }
                                    
                                    VStack(spacing: 8) {
                                        ForEach(tasks) { task in
                                            HStack {
                                                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                                    .foregroundColor(task.isCompleted ? .appAccentSecondary : .appTextMuted)
                                                
                                                Text(task.title)
                                                    .font(.system(size: 15))
                                                    .foregroundColor(task.isCompleted ? .appTextMuted : .appTextPrimary)
                                                    .strikethrough(task.isCompleted, color: .appTextMuted)
                                                
                                                Spacer()
                                                
                                                PriorityBadge(priority: task.priority)
                                            }
                                            .padding(14)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color.appCardBackground)
                                            )
                                        }
                                    }
                                }
                            }
                        }
                        
                        if dayPlan.tasks.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "calendar.badge.plus")
                                    .font(.system(size: 40))
                                    .foregroundColor(.appTextMuted)
                                
                                Text("No tasks for this day")
                                    .font(.system(size: 16))
                                    .foregroundColor(.appTextSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        }
                        
                        // Reflection Preview
                        if let reflection = dayPlan.reflection {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Day Reflection")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.appTextSecondary)
                                
                                CardView {
                                    VStack(alignment: .leading, spacing: 12) {
                                        if !reflection.whatWorked.isEmpty {
                                            ReflectionItem(icon: "checkmark.circle", label: "What Worked", text: reflection.whatWorked)
                                        }
                                        
                                        if !reflection.improvementInsight.isEmpty {
                                            ReflectionItem(icon: "lightbulb", label: "Insight", text: reflection.improvementInsight)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.appAccentPrimary)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Reflection Item
struct ReflectionItem: View {
    let icon: String
    let label: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(.appAccentPrimary)
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.appTextMuted)
            }
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.appTextSecondary)
                .lineLimit(3)
        }
    }
}

#Preview {
    NavigationStack {
        WeeklyPlannerView()
            .environmentObject(AppViewModel())
    }
}

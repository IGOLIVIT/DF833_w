//
//  ReflectionView.swift
//  DF833_w
//

import SwiftUI

struct ReflectionView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Tab Selector
                tabSelector
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                
                TabView(selection: $selectedTab) {
                    DailyReflectionTab()
                        .tag(0)
                    
                    WeeklyReflectionTab()
                        .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .navigationTitle("Reflect")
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
    }
    
    private var tabSelector: some View {
        HStack(spacing: 0) {
            TabButton(title: "Daily", isSelected: selectedTab == 0) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = 0
                }
            }
            
            TabButton(title: "Weekly", isSelected: selectedTab == 1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = 1
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCardBackground)
        )
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(isSelected ? .appTextPrimary : .appTextMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected ? Color.appSecondaryBackground : Color.clear)
                )
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Daily Reflection Tab
struct DailyReflectionTab: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var whatWorked = ""
    @State private var whatDrained = ""
    @State private var insight = ""
    @State private var rating = 3
    @State private var isSaved = false
    @State private var showSaveAnimation = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Date Header
                VStack(spacing: 4) {
                    Text("Today's Reflection")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.appTextPrimary)
                    
                    Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.system(size: 14))
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 16)
                .fadeSlideIn(delay: 0.1)
                
                // Day Summary
                daySummaryCard
                    .fadeSlideIn(delay: 0.2)
                
                // What Worked
                ReflectionInput(
                    icon: "checkmark.circle",
                    iconColor: .appAccentSecondary,
                    title: "What Worked Well",
                    placeholder: "What went well today? What helped you focus?",
                    text: $whatWorked
                )
                .fadeSlideIn(delay: 0.3)
                
                // What Drained Energy
                ReflectionInput(
                    icon: "battery.25",
                    iconColor: .orange,
                    title: "What Drained Energy",
                    placeholder: "What felt draining? What took more effort than expected?",
                    text: $whatDrained
                )
                .fadeSlideIn(delay: 0.4)
                
                // Improvement Insight
                ReflectionInput(
                    icon: "lightbulb",
                    iconColor: .appAccentPrimary,
                    title: "One Improvement Insight",
                    placeholder: "What's one thing you'd do differently tomorrow?",
                    text: $insight
                )
                .fadeSlideIn(delay: 0.5)
                
                // Rating
                VStack(alignment: .leading, spacing: 12) {
                    Text("How was your day overall?")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appTextPrimary)
                    
                    HStack(spacing: 12) {
                        ForEach(1...5, id: \.self) { value in
                            RatingButton(value: value, isSelected: rating >= value) {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    rating = value
                                }
                            }
                        }
                    }
                }
                .fadeSlideIn(delay: 0.6)
                
                // Save Button
                Button(action: saveReflection) {
                    HStack {
                        if showSaveAnimation {
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .bold))
                        }
                        Text(isSaved ? "Saved" : "Save Reflection")
                    }
                }
                .buttonStyle(PrimaryButtonStyle(isEnabled: canSave))
                .disabled(!canSave)
                .fadeSlideIn(delay: 0.7)
                
                Spacer(minLength: 32)
            }
            .padding(.horizontal, 20)
        }
        .onAppear(perform: loadExistingReflection)
    }
    
    private var daySummaryCard: some View {
        CardView {
            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("\(viewModel.todayPlan.completedTasks)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.appAccentSecondary)
                    
                    Text("Completed")
                        .font(.system(size: 11))
                        .foregroundColor(.appTextMuted)
                }
                
                VStack(spacing: 4) {
                    Text("\(viewModel.todayPlan.totalTasks - viewModel.todayPlan.completedTasks)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.appTextSecondary)
                    
                    Text("Remaining")
                        .font(.system(size: 11))
                        .foregroundColor(.appTextMuted)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: viewModel.todayPlan.energyLevel.icon)
                        .font(.system(size: 20))
                        .foregroundColor(.appAccentPrimary)
                    
                    Text(viewModel.todayPlan.energyLevel.rawValue)
                        .font(.system(size: 11))
                        .foregroundColor(.appTextMuted)
                }
            }
        }
    }
    
    private var canSave: Bool {
        !whatWorked.isEmpty || !whatDrained.isEmpty || !insight.isEmpty
    }
    
    private func saveReflection() {
        let reflection = DayReflection(
            date: viewModel.selectedDate,
            whatWorked: whatWorked,
            whatDrainedEnergy: whatDrained,
            improvementInsight: insight,
            overallRating: rating
        )
        
        viewModel.saveReflection(reflection)
        
        withAnimation(.easeInOut(duration: 0.3)) {
            showSaveAnimation = true
            isSaved = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showSaveAnimation = false
            }
        }
    }
    
    private func loadExistingReflection() {
        if let existing = viewModel.getReflection() {
            whatWorked = existing.whatWorked
            whatDrained = existing.whatDrainedEnergy
            insight = existing.improvementInsight
            rating = existing.overallRating
            isSaved = true
        }
    }
}

// MARK: - Weekly Reflection Tab
struct WeeklyReflectionTab: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 4) {
                    Text("Weekly Summary")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.appTextPrimary)
                    
                    Text(weekDateRange)
                        .font(.system(size: 14))
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 16)
                .fadeSlideIn(delay: 0.1)
                
                // Week Stats
                weekStatsCard
                    .fadeSlideIn(delay: 0.2)
                
                // Reflections Overview
                reflectionsOverview
                    .fadeSlideIn(delay: 0.3)
                
                // Key Insights from the Week
                if hasInsights {
                    weekInsightsSection
                        .fadeSlideIn(delay: 0.4)
                }
                
                // Patterns & Learnings
                patternsSection
                    .fadeSlideIn(delay: 0.5)
                
                Spacer(minLength: 32)
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var weekDateRange: String {
        let startDate = viewModel.currentWeekPlan.weekStartDate
        let endDate = Calendar.current.date(byAdding: .day, value: 6, to: startDate) ?? startDate
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
    
    private var weekStatsCard: some View {
        CardView {
            VStack(spacing: 20) {
                // Progress Ring
                HStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .stroke(Color.appDividerColor, lineWidth: 8)
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .trim(from: 0, to: viewModel.weekProgress)
                            .stroke(Color.appAccentPrimary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 80, height: 80)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 0) {
                            Text("\(Int(viewModel.weekProgress * 100))")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.appTextPrimary)
                            
                            Text("%")
                                .font(.system(size: 12))
                                .foregroundColor(.appTextMuted)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        StatRow(label: "Tasks Completed", value: "\(viewModel.currentWeekPlan.completedTasks)/\(viewModel.currentWeekPlan.totalTasks)")
                        StatRow(label: "Reflections Done", value: "\(viewModel.currentWeekPlan.reflectionsCompleted)/7")
                        StatRow(label: "Overloaded Days", value: "\(viewModel.currentWeekPlan.overloadedDays.count)")
                    }
                }
            }
        }
    }
    
    private var reflectionsOverview: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Daily Reflections")
            
            VStack(spacing: 8) {
                ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                    ReflectionDayRow(dayPlan: dayPlan)
                }
            }
        }
    }
    
    private var hasInsights: Bool {
        viewModel.currentWeekPlan.dayPlans.contains { $0.reflection?.isComplete == true }
    }
    
    private var weekInsightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Key Insights This Week")
            
            VStack(spacing: 8) {
                ForEach(completedReflections) { reflection in
                    if !reflection.improvementInsight.isEmpty {
                        InsightCard(insight: reflection.improvementInsight, date: reflection.date)
                    }
                }
            }
        }
    }
    
    private var completedReflections: [DayReflection] {
        viewModel.currentWeekPlan.dayPlans.compactMap { $0.reflection }.filter { $0.isComplete }
    }
    
    private var patternsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Patterns & Learning")
            
            CardView {
                VStack(alignment: .leading, spacing: 16) {
                    PatternItem(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Productivity Trend",
                        description: productivityTrend
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    PatternItem(
                        icon: "calendar",
                        title: "Best Planning Days",
                        description: bestDaysDescription
                    )
                    
                    Divider()
                        .background(Color.appDividerColor)
                    
                    PatternItem(
                        icon: "brain",
                        title: "Focus Tip",
                        description: "Consider batching similar tasks together to reduce context switching."
                    )
                }
            }
        }
    }
    
    private var productivityTrend: String {
        let completionRate = viewModel.weekProgress
        if completionRate >= 0.8 {
            return "Excellent week! You completed \(Int(completionRate * 100))% of your planned tasks."
        } else if completionRate >= 0.5 {
            return "Solid progress. You're completing most of what you plan."
        } else if completionRate > 0 {
            return "Room for improvement. Consider planning fewer, higher-impact tasks."
        } else {
            return "Start by adding a few key tasks to your week."
        }
    }
    
    private var bestDaysDescription: String {
        let sortedDays = viewModel.currentWeekPlan.dayPlans
            .filter { $0.totalTasks > 0 }
            .sorted { 
                let rate1 = $0.totalTasks > 0 ? Double($0.completedTasks) / Double($0.totalTasks) : 0
                let rate2 = $1.totalTasks > 0 ? Double($1.completedTasks) / Double($1.totalTasks) : 0
                return rate1 > rate2
            }
        
        if let bestDay = sortedDays.first {
            let dayName = bestDay.date.formatted(.dateTime.weekday(.wide))
            return "\(dayName) had your highest completion rate."
        }
        return "Complete some tasks to see your patterns."
    }
}

// MARK: - Reflection Input
struct ReflectionInput: View {
    let icon: String
    let iconColor: Color
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(iconColor)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appTextPrimary)
            }
            
            TextEditor(text: $text)
                .font(.system(size: 15))
                .foregroundColor(.appTextPrimary)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 80)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.appCardBackground)
                )
                .overlay(
                    Group {
                        if text.isEmpty {
                            Text(placeholder)
                                .font(.system(size: 15))
                                .foregroundColor(.appTextMuted)
                                .padding(18)
                                .allowsHitTesting(false)
                        }
                    },
                    alignment: .topLeading
                )
        }
    }
}

// MARK: - Rating Button
struct RatingButton: View {
    let value: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isSelected ? "star.fill" : "star")
                .font(.system(size: 28))
                .foregroundColor(isSelected ? .appAccentPrimary : .appTextMuted)
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.appTextMuted)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.appTextPrimary)
        }
    }
}

// MARK: - Reflection Day Row
struct ReflectionDayRow: View {
    let dayPlan: DayPlan
    
    var body: some View {
        HStack(spacing: 12) {
            Text(dayPlan.date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appTextSecondary)
                .frame(width: 40, alignment: .leading)
            
            if let reflection = dayPlan.reflection, reflection.isComplete {
                HStack(spacing: 6) {
                    ForEach(0..<reflection.overallRating, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.appAccentPrimary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.appAccentSecondary)
            } else {
                Text("Not completed")
                    .font(.system(size: 13))
                    .foregroundColor(.appTextMuted)
                
                Spacer()
                
                Circle()
                    .stroke(Color.appDividerColor, lineWidth: 1.5)
                    .frame(width: 16, height: 16)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCardBackground)
        )
    }
}

// MARK: - Insight Card
struct InsightCard: View {
    let insight: String
    let date: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.appAccentPrimary)
                
                Text(date.formatted(.dateTime.weekday(.abbreviated)))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.appTextMuted)
            }
            
            Text(insight)
                .font(.system(size: 14))
                .foregroundColor(.appTextSecondary)
                .lineLimit(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appAccentPrimary.opacity(0.1))
        )
    }
}

// MARK: - Pattern Item
struct PatternItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccentPrimary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appTextPrimary)
                
                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(.appTextSecondary)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ReflectionView()
            .environmentObject(AppViewModel())
    }
}

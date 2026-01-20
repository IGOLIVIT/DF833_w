//
//  AppViewModel.swift
//  DF833_w
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AppViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    
    @Published var currentWeekPlan: WeekPlan
    @Published var statistics: UserStatistics
    @Published var selectedDate: Date
    
    // MARK: - Computed Properties
    var todayPlan: DayPlan {
        get {
            let calendar = Calendar.current
            if let index = currentWeekPlan.dayPlans.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: selectedDate) }) {
                return currentWeekPlan.dayPlans[index]
            }
            return currentWeekPlan.dayPlans.first ?? DayPlan(date: Date())
        }
        set {
            let calendar = Calendar.current
            if let index = currentWeekPlan.dayPlans.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: selectedDate) }) {
                currentWeekPlan.dayPlans[index] = newValue
                saveData()
            }
        }
    }
    
    var todayFocusTasks: [DayTask] {
        todayPlan.tasks
            .filter { $0.priority == .high || $0.priority == .medium }
            .sorted { $0.priority.energyCost > $1.priority.energyCost }
            .prefix(3)
            .map { $0 }
    }
    
    var weekProgress: Double {
        currentWeekPlan.completionPercentage
    }
    
    var learningSuggestions: [LearningSuggestion] {
        generateSuggestions()
    }
    
    // MARK: - Initialization
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.selectedDate = Date()
        
        // Initialize with current week
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysToMonday = (weekday == 1) ? -6 : (2 - weekday)
        let weekStart = calendar.date(byAdding: .day, value: daysToMonday, to: today) ?? today
        
        self.currentWeekPlan = WeekPlan(weekStartDate: calendar.startOfDay(for: weekStart))
        self.statistics = UserStatistics()
        
        loadData()
    }
    
    // MARK: - Task Management
    func addTask(_ task: DayTask, to date: Date? = nil) {
        let targetDate = date ?? selectedDate
        let calendar = Calendar.current
        
        if let index = currentWeekPlan.dayPlans.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: targetDate) }) {
            currentWeekPlan.dayPlans[index].tasks.append(task)
            statistics.totalTimeStructured += 30 // Assume 30 min per task
            saveData()
        }
    }
    
    func updateTask(_ task: DayTask) {
        for dayIndex in currentWeekPlan.dayPlans.indices {
            if let taskIndex = currentWeekPlan.dayPlans[dayIndex].tasks.firstIndex(where: { $0.id == task.id }) {
                let wasCompleted = currentWeekPlan.dayPlans[dayIndex].tasks[taskIndex].isCompleted
                currentWeekPlan.dayPlans[dayIndex].tasks[taskIndex] = task
                
                if task.isCompleted && !wasCompleted {
                    statistics.completedPriorityBlocks += 1
                    statistics.updateStreak(forDate: Date())
                }
                
                saveData()
                return
            }
        }
    }
    
    func deleteTask(_ task: DayTask) {
        for dayIndex in currentWeekPlan.dayPlans.indices {
            if let taskIndex = currentWeekPlan.dayPlans[dayIndex].tasks.firstIndex(where: { $0.id == task.id }) {
                currentWeekPlan.dayPlans[dayIndex].tasks.remove(at: taskIndex)
                saveData()
                return
            }
        }
    }
    
    func toggleTaskCompletion(_ task: DayTask) {
        var updatedTask = task
        updatedTask.isCompleted.toggle()
        updateTask(updatedTask)
    }
    
    func moveTask(_ task: DayTask, to timeBlock: TimeBlock) {
        var updatedTask = task
        updatedTask.timeBlock = timeBlock
        updateTask(updatedTask)
    }
    
    func canAddHighPriorityTask(to date: Date? = nil) -> Bool {
        let targetDate = date ?? selectedDate
        let calendar = Calendar.current
        
        if let dayPlan = currentWeekPlan.dayPlans.first(where: { calendar.isDate($0.date, inSameDayAs: targetDate) }) {
            return dayPlan.highPriorityCount < 3
        }
        return true
    }
    
    // MARK: - Energy Level
    func setEnergyLevel(_ level: EnergyLevel, for date: Date? = nil) {
        let targetDate = date ?? selectedDate
        let calendar = Calendar.current
        
        if let index = currentWeekPlan.dayPlans.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: targetDate) }) {
            currentWeekPlan.dayPlans[index].energyLevel = level
            saveData()
        }
    }
    
    // MARK: - Reflection
    func saveReflection(_ reflection: DayReflection, for date: Date? = nil) {
        let targetDate = date ?? selectedDate
        let calendar = Calendar.current
        
        if let index = currentWeekPlan.dayPlans.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: targetDate) }) {
            currentWeekPlan.dayPlans[index].reflection = reflection
            saveData()
        }
    }
    
    func getReflection(for date: Date? = nil) -> DayReflection? {
        let targetDate = date ?? selectedDate
        let calendar = Calendar.current
        
        if let dayPlan = currentWeekPlan.dayPlans.first(where: { calendar.isDate($0.date, inSameDayAs: targetDate) }) {
            return dayPlan.reflection
        }
        return nil
    }
    
    // MARK: - Week Navigation
    func getDayPlan(for date: Date) -> DayPlan? {
        let calendar = Calendar.current
        return currentWeekPlan.dayPlans.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
    }
    
    // MARK: - Suggestions
    private func generateSuggestions() -> [LearningSuggestion] {
        var suggestions: [LearningSuggestion] = []
        
        // Check for overloaded days
        for dayPlan in currentWeekPlan.overloadedDays {
            let dayName = dayPlan.date.formatted(.dateTime.weekday(.wide))
            suggestions.append(LearningSuggestion(
                message: "\(dayName) has too many high-energy tasks. Consider redistributing.",
                type: .warning
            ))
        }
        
        // Check today's balance
        if todayPlan.highPriorityCount >= 3 {
            suggestions.append(LearningSuggestion(
                message: "You've reached the maximum high-priority tasks for today. Focus on what matters most.",
                type: .tip
            ))
        }
        
        // Check streak
        if statistics.consistencyStreak >= 3 {
            suggestions.append(LearningSuggestion(
                message: "Great consistency! You've been structuring your days for \(statistics.consistencyStreak) days.",
                type: .encouragement
            ))
        }
        
        // Check if reflection is pending
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        if let yesterdayPlan = getDayPlan(for: yesterday),
           yesterdayPlan.reflection == nil && !yesterdayPlan.tasks.isEmpty {
            suggestions.append(LearningSuggestion(
                message: "Take a moment to reflect on yesterday. Learning from experience improves planning.",
                type: .tip
            ))
        }
        
        return suggestions
    }
    
    // MARK: - Statistics
    func resetAllProgress() {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysToMonday = (weekday == 1) ? -6 : (2 - weekday)
        let weekStart = calendar.date(byAdding: .day, value: daysToMonday, to: today) ?? today
        
        currentWeekPlan = WeekPlan(weekStartDate: calendar.startOfDay(for: weekStart))
        statistics = UserStatistics()
        hasCompletedOnboarding = false
        saveData()
    }
    
    // MARK: - Persistence
    private func saveData() {
        let encoder = JSONEncoder()
        
        if let weekData = try? encoder.encode(currentWeekPlan) {
            UserDefaults.standard.set(weekData, forKey: "currentWeekPlan")
        }
        
        if let statsData = try? encoder.encode(statistics) {
            UserDefaults.standard.set(statsData, forKey: "statistics")
        }
    }
    
    private func loadData() {
        let decoder = JSONDecoder()
        
        if let weekData = UserDefaults.standard.data(forKey: "currentWeekPlan"),
           let weekPlan = try? decoder.decode(WeekPlan.self, from: weekData) {
            // Check if it's still the current week
            let calendar = Calendar.current
            if calendar.isDate(weekPlan.weekStartDate, equalTo: currentWeekPlan.weekStartDate, toGranularity: .weekOfYear) {
                self.currentWeekPlan = weekPlan
            }
        }
        
        if let statsData = UserDefaults.standard.data(forKey: "statistics"),
           let stats = try? decoder.decode(UserStatistics.self, from: statsData) {
            self.statistics = stats
        }
    }
}

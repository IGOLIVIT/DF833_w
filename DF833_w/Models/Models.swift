//
//  Models.swift
//  DF833_w
//

import Foundation

// MARK: - Priority Level
enum PriorityLevel: String, Codable, CaseIterable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    
    var color: String {
        switch self {
        case .high: return "AccentPrimary"
        case .medium: return "AccentSecondary"
        case .low: return "TextMuted"
        }
    }
    
    var energyCost: Int {
        switch self {
        case .high: return 3
        case .medium: return 2
        case .low: return 1
        }
    }
}

// MARK: - Energy Level
enum EnergyLevel: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var icon: String {
        switch self {
        case .low: return "battery.25"
        case .medium: return "battery.50"
        case .high: return "battery.100"
        }
    }
    
    var description: String {
        switch self {
        case .low: return "Take it easy today"
        case .medium: return "Balanced energy"
        case .high: return "Ready to focus"
        }
    }
}

// MARK: - Time Block
enum TimeBlock: String, Codable, CaseIterable {
    case morning = "Morning"
    case midday = "Midday"
    case evening = "Evening"
    
    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .midday: return "sun.max.fill"
        case .evening: return "moon.fill"
        }
    }
    
    var timeRange: String {
        switch self {
        case .morning: return "6:00 - 12:00"
        case .midday: return "12:00 - 18:00"
        case .evening: return "18:00 - 22:00"
        }
    }
}

// MARK: - Task
struct DayTask: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var priority: PriorityLevel
    var timeBlock: TimeBlock
    var isCompleted: Bool
    var energyCost: Int
    var createdAt: Date
    
    init(id: UUID = UUID(), title: String, priority: PriorityLevel, timeBlock: TimeBlock, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.priority = priority
        self.timeBlock = timeBlock
        self.isCompleted = isCompleted
        self.energyCost = priority.energyCost
        self.createdAt = Date()
    }
}

// MARK: - Day Plan
struct DayPlan: Identifiable, Codable {
    let id: UUID
    var date: Date
    var tasks: [DayTask]
    var energyLevel: EnergyLevel
    var reflection: DayReflection?
    
    init(id: UUID = UUID(), date: Date, tasks: [DayTask] = [], energyLevel: EnergyLevel = .medium) {
        self.id = id
        self.date = date
        self.tasks = tasks
        self.energyLevel = energyLevel
        self.reflection = nil
    }
    
    var completedTasks: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var totalTasks: Int {
        tasks.count
    }
    
    var highPriorityCount: Int {
        tasks.filter { $0.priority == .high }.count
    }
    
    var totalEnergyCost: Int {
        tasks.reduce(0) { $0 + $1.energyCost }
    }
    
    var isOverloaded: Bool {
        highPriorityCount > 3 || totalEnergyCost > 12
    }
    
    func tasks(for block: TimeBlock) -> [DayTask] {
        tasks.filter { $0.timeBlock == block }
    }
}

// MARK: - Day Reflection
struct DayReflection: Identifiable, Codable {
    let id: UUID
    var date: Date
    var whatWorked: String
    var whatDrainedEnergy: String
    var improvementInsight: String
    var overallRating: Int // 1-5
    
    init(id: UUID = UUID(), date: Date, whatWorked: String = "", whatDrainedEnergy: String = "", improvementInsight: String = "", overallRating: Int = 3) {
        self.id = id
        self.date = date
        self.whatWorked = whatWorked
        self.whatDrainedEnergy = whatDrainedEnergy
        self.improvementInsight = improvementInsight
        self.overallRating = overallRating
    }
    
    var isComplete: Bool {
        !whatWorked.isEmpty && !whatDrainedEnergy.isEmpty && !improvementInsight.isEmpty
    }
}

// MARK: - Week Plan
struct WeekPlan: Identifiable, Codable {
    let id: UUID
    var weekStartDate: Date
    var dayPlans: [DayPlan]
    
    init(id: UUID = UUID(), weekStartDate: Date) {
        self.id = id
        self.weekStartDate = weekStartDate
        self.dayPlans = (0..<7).map { dayOffset in
            let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: weekStartDate) ?? weekStartDate
            return DayPlan(date: date)
        }
    }
    
    var totalTasks: Int {
        dayPlans.reduce(0) { $0 + $1.totalTasks }
    }
    
    var completedTasks: Int {
        dayPlans.reduce(0) { $0 + $1.completedTasks }
    }
    
    var completionPercentage: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    var overloadedDays: [DayPlan] {
        dayPlans.filter { $0.isOverloaded }
    }
    
    var reflectionsCompleted: Int {
        dayPlans.filter { $0.reflection?.isComplete == true }.count
    }
}

// MARK: - User Statistics
struct UserStatistics: Codable {
    var totalTimeStructured: Int // in minutes
    var completedPriorityBlocks: Int
    var consistencyStreak: Int
    var weeklyCompletionHistory: [Double]
    var lastActiveDate: Date?
    
    init() {
        self.totalTimeStructured = 0
        self.completedPriorityBlocks = 0
        self.consistencyStreak = 0
        self.weeklyCompletionHistory = []
        self.lastActiveDate = nil
    }
    
    mutating func updateStreak(forDate date: Date) {
        let calendar = Calendar.current
        if let lastDate = lastActiveDate {
            if calendar.isDate(date, inSameDayAs: lastDate) {
                return
            } else if let dayBefore = calendar.date(byAdding: .day, value: -1, to: date),
                      calendar.isDate(dayBefore, inSameDayAs: lastDate) {
                consistencyStreak += 1
            } else {
                consistencyStreak = 1
            }
        } else {
            consistencyStreak = 1
        }
        lastActiveDate = date
    }
}

// MARK: - Learning Suggestion
struct LearningSuggestion: Identifiable {
    let id: UUID
    let message: String
    let type: SuggestionType
    
    enum SuggestionType {
        case warning
        case tip
        case encouragement
    }
    
    init(id: UUID = UUID(), message: String, type: SuggestionType) {
        self.id = id
        self.message = message
        self.type = type
    }
}

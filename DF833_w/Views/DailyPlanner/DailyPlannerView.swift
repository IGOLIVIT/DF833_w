//
//  DailyPlannerView.swift
//  DF833_w
//

import SwiftUI

struct DailyPlannerView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showAddTask = false
    @State private var editingTask: DayTask? = nil
    @State private var showValidationAlert = false
    @State private var validationMessage = ""
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Date Selector
                    dateSelector
                        .fadeSlideIn(delay: 0.1)
                    
                    // Time Blocks
                    ForEach(TimeBlock.allCases, id: \.self) { block in
                        timeBlockSection(block)
                            .fadeSlideIn(delay: 0.1 + Double(TimeBlock.allCases.firstIndex(of: block) ?? 0) * 0.1)
                    }
                    
                    // Add Task Button
                    addTaskButton
                        .fadeSlideIn(delay: 0.4)
                    
                    // Day Summary
                    daySummary
                        .fadeSlideIn(delay: 0.5)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Daily Planner")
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
        .sheet(isPresented: $showAddTask) {
            AddTaskSheet(onSave: { task in
                if task.priority == .high && !viewModel.canAddHighPriorityTask() {
                    validationMessage = "You can only have 3 high-priority tasks per day. Consider redistributing your tasks."
                    showValidationAlert = true
                } else {
                    viewModel.addTask(task)
                }
            })
        }
        .sheet(item: $editingTask) { task in
            EditTaskSheet(task: task, onSave: { updatedTask in
                if updatedTask.priority == .high && task.priority != .high && !viewModel.canAddHighPriorityTask() {
                    validationMessage = "You can only have 3 high-priority tasks per day."
                    showValidationAlert = true
                } else {
                    viewModel.updateTask(updatedTask)
                }
            }, onDelete: {
                viewModel.deleteTask(task)
            })
        }
        .alert("Task Limit Reached", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(validationMessage)
        }
    }
    
    // MARK: - Date Selector
    private var dateSelector: some View {
        HStack {
            ForEach(viewModel.currentWeekPlan.dayPlans) { dayPlan in
                DateButton(
                    dayPlan: dayPlan,
                    isSelected: Calendar.current.isDate(dayPlan.date, inSameDayAs: viewModel.selectedDate)
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectDate(dayPlan.date)
                    }
                }
            }
        }
    }
    
    // MARK: - Time Block Section
    private func timeBlockSection(_ block: TimeBlock) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: block.icon)
                    .font(.system(size: 16))
                    .foregroundColor(blockColor(block))
                
                Text(block.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Text(block.timeRange)
                    .font(.system(size: 12))
                    .foregroundColor(.appTextMuted)
            }
            
            let tasks = viewModel.todayPlan.tasks(for: block)
            
            if tasks.isEmpty {
                EmptyTimeBlockCard(block: block) {
                    showAddTask = true
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(tasks) { task in
                        TaskCard(task: task, onToggle: {
                            viewModel.toggleTaskCompletion(task)
                        }, onEdit: {
                            editingTask = task
                        })
                    }
                }
            }
        }
    }
    
    private func blockColor(_ block: TimeBlock) -> Color {
        switch block {
        case .morning: return .orange
        case .midday: return .appAccentPrimary
        case .evening: return .appAccentSecondary
        }
    }
    
    // MARK: - Add Task Button
    private var addTaskButton: some View {
        Button(action: { showAddTask = true }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
                Text("Add Task")
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundColor(.appAccentPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.appAccentPrimary.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [8]))
            )
        }
        .buttonStyle(CardButtonStyle())
    }
    
    // MARK: - Day Summary
    private var daySummary: some View {
        CardView {
            VStack(spacing: 16) {
                HStack {
                    Text("Day Summary")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                }
                
                HStack(spacing: 24) {
                    SummaryItem(
                        title: "Tasks",
                        value: "\(viewModel.todayPlan.totalTasks)",
                        color: .appTextPrimary
                    )
                    
                    SummaryItem(
                        title: "High Priority",
                        value: "\(viewModel.todayPlan.highPriorityCount)/3",
                        color: viewModel.todayPlan.highPriorityCount >= 3 ? .orange : .appAccentPrimary
                    )
                    
                    SummaryItem(
                        title: "Energy Cost",
                        value: "\(viewModel.todayPlan.totalEnergyCost)",
                        color: viewModel.todayPlan.isOverloaded ? .orange : .appAccentSecondary
                    )
                }
                
                if viewModel.todayPlan.isOverloaded {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.orange)
                        
                        Text("This day may be overloaded. Consider moving some tasks.")
                            .font(.system(size: 13))
                            .foregroundColor(.orange)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.orange.opacity(0.1))
                    )
                }
            }
        }
    }
}

// MARK: - Date Button
struct DateButton: View {
    let dayPlan: DayPlan
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(dayPlan.date.formatted(.dateTime.weekday(.narrow)))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? .appAccentPrimary : .appTextMuted)
                
                Text(dayPlan.date.formatted(.dateTime.day()))
                    .font(.system(size: 16, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .appTextPrimary : .appTextSecondary)
                
                if !dayPlan.tasks.isEmpty {
                    Circle()
                        .fill(dayPlan.completedTasks == dayPlan.totalTasks ? Color.appAccentSecondary : Color.appAccentPrimary)
                        .frame(width: 6, height: 6)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 6, height: 6)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.appAccentPrimary.opacity(0.15) : Color.clear)
            )
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Empty Time Block Card
struct EmptyTimeBlockCard: View {
    let block: TimeBlock
    let onAdd: () -> Void
    
    var body: some View {
        Button(action: onAdd) {
            HStack {
                Image(systemName: "plus")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextMuted)
                
                Text("Add task for \(block.rawValue.lowercased())")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appCardBackground.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.appDividerColor, style: StrokeStyle(lineWidth: 1, dash: [5]))
                    )
            )
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Task Card
struct TaskCard: View {
    let task: DayTask
    let onToggle: () -> Void
    let onEdit: () -> Void
    
    var body: some View {
        CardView {
            HStack(spacing: 14) {
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .stroke(task.isCompleted ? Color.appAccentSecondary : Color.appDividerColor, lineWidth: 2)
                            .frame(width: 26, height: 26)
                        
                        if task.isCompleted {
                            Circle()
                                .fill(Color.appAccentSecondary)
                                .frame(width: 26, height: 26)
                            
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.appPrimaryBackground)
                        }
                    }
                }
                .buttonStyle(CardButtonStyle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(task.isCompleted ? .appTextMuted : .appTextPrimary)
                        .strikethrough(task.isCompleted, color: .appTextMuted)
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 10))
                            Text("\(task.energyCost)")
                                .font(.system(size: 11))
                        }
                        .foregroundColor(.appTextMuted)
                    }
                }
                
                Spacer()
                
                PriorityBadge(priority: task.priority)
                
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.system(size: 14))
                        .foregroundColor(.appTextMuted)
                        .padding(8)
                }
                .buttonStyle(CardButtonStyle())
            }
        }
    }
}

// MARK: - Summary Item
struct SummaryItem: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.appTextMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Add Task Sheet
struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (DayTask) -> Void
    
    @State private var title = ""
    @State private var priority: PriorityLevel = .medium
    @State private var timeBlock: TimeBlock = .morning
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appPrimaryBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Task Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            TextField("What needs to be done?", text: $title)
                                .font(.system(size: 16))
                                .foregroundColor(.appTextPrimary)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appCardBackground)
                                )
                        }
                        
                        // Priority Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Priority Level")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            HStack(spacing: 12) {
                                ForEach(PriorityLevel.allCases, id: \.self) { level in
                                    PrioritySelectionButton(
                                        level: level,
                                        isSelected: priority == level
                                    ) {
                                        priority = level
                                    }
                                }
                            }
                        }
                        
                        // Time Block Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Time Block")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            VStack(spacing: 8) {
                                ForEach(TimeBlock.allCases, id: \.self) { block in
                                    TimeBlockSelectionButton(
                                        block: block,
                                        isSelected: timeBlock == block
                                    ) {
                                        timeBlock = block
                                    }
                                }
                            }
                        }
                        
                        Spacer(minLength: 32)
                        
                        Button(action: saveTask) {
                            Text("Add Task")
                        }
                        .buttonStyle(PrimaryButtonStyle(isEnabled: !title.isEmpty))
                        .disabled(title.isEmpty)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appTextSecondary)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    private func saveTask() {
        let task = DayTask(title: title, priority: priority, timeBlock: timeBlock)
        onSave(task)
        dismiss()
    }
}

// MARK: - Edit Task Sheet
struct EditTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    let task: DayTask
    let onSave: (DayTask) -> Void
    let onDelete: () -> Void
    
    @State private var title: String
    @State private var priority: PriorityLevel
    @State private var timeBlock: TimeBlock
    @State private var showDeleteConfirmation = false
    
    init(task: DayTask, onSave: @escaping (DayTask) -> Void, onDelete: @escaping () -> Void) {
        self.task = task
        self.onSave = onSave
        self.onDelete = onDelete
        _title = State(initialValue: task.title)
        _priority = State(initialValue: task.priority)
        _timeBlock = State(initialValue: task.timeBlock)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appPrimaryBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Task Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            TextField("What needs to be done?", text: $title)
                                .font(.system(size: 16))
                                .foregroundColor(.appTextPrimary)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appCardBackground)
                                )
                        }
                        
                        // Priority Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Priority Level")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            HStack(spacing: 12) {
                                ForEach(PriorityLevel.allCases, id: \.self) { level in
                                    PrioritySelectionButton(
                                        level: level,
                                        isSelected: priority == level
                                    ) {
                                        priority = level
                                    }
                                }
                            }
                        }
                        
                        // Time Block Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Time Block")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.appTextSecondary)
                            
                            VStack(spacing: 8) {
                                ForEach(TimeBlock.allCases, id: \.self) { block in
                                    TimeBlockSelectionButton(
                                        block: block,
                                        isSelected: timeBlock == block
                                    ) {
                                        timeBlock = block
                                    }
                                }
                            }
                        }
                        
                        Spacer(minLength: 32)
                        
                        VStack(spacing: 12) {
                            Button(action: saveTask) {
                                Text("Save Changes")
                            }
                            .buttonStyle(PrimaryButtonStyle(isEnabled: !title.isEmpty))
                            .disabled(title.isEmpty)
                            
                            Button(action: { showDeleteConfirmation = true }) {
                                Text("Delete Task")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.red)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appTextSecondary)
                }
            }
            .alert("Delete Task?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    onDelete()
                    dismiss()
                }
            } message: {
                Text("This action cannot be undone.")
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    private func saveTask() {
        var updatedTask = task
        updatedTask.title = title
        updatedTask.priority = priority
        updatedTask.timeBlock = timeBlock
        onSave(updatedTask)
        dismiss()
    }
}

// MARK: - Priority Selection Button
struct PrioritySelectionButton: View {
    let level: PriorityLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(level.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? Color(level.color) : .appTextMuted)
                
                Text("⚡️ \(level.energyCost)")
                    .font(.system(size: 11))
                    .foregroundColor(.appTextMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(level.color).opacity(0.15) : Color.appCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color(level.color).opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(CardButtonStyle())
    }
}

// MARK: - Time Block Selection Button
struct TimeBlockSelectionButton: View {
    let block: TimeBlock
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: block.icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? blockColor : .appTextMuted)
                    .frame(width: 28)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(block.rawValue)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(isSelected ? .appTextPrimary : .appTextSecondary)
                    
                    Text(block.timeRange)
                        .font(.system(size: 12))
                        .foregroundColor(.appTextMuted)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(blockColor)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? blockColor.opacity(0.1) : Color.appCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? blockColor.opacity(0.3) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(CardButtonStyle())
    }
    
    private var blockColor: Color {
        switch block {
        case .morning: return .orange
        case .midday: return .appAccentPrimary
        case .evening: return .appAccentSecondary
        }
    }
}

#Preview {
    NavigationStack {
        DailyPlannerView()
            .environmentObject(AppViewModel())
    }
}

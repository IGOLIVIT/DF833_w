//
//  OnboardingView.swift
//  DF833_w
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingPage1()
                    .tag(0)
                
                OnboardingPage2()
                    .tag(1)
                
                OnboardingPage3()
                    .tag(2)
                
                OnboardingPage4(onComplete: completeOnboarding)
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)
            
            VStack {
                Spacer()
                
                // Page Indicator
                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color.appAccentPrimary : Color.appDividerColor)
                            .frame(width: 8, height: 8)
                            .scaleEffect(index == currentPage ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 100)
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation {
            viewModel.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Page 1: Awareness
struct OnboardingPage1: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Abstract Background Illustration
            ZStack {
                // Layered circles for abstract effect
                Circle()
                    .fill(Color.appAccentPrimary.opacity(0.1))
                    .frame(width: 280, height: 280)
                    .offset(x: -30, y: -20)
                
                Circle()
                    .fill(Color.appAccentSecondary.opacity(0.08))
                    .frame(width: 220, height: 220)
                    .offset(x: 40, y: 30)
                
                Circle()
                    .fill(Color.appAccentPrimary.opacity(0.15))
                    .frame(width: 140, height: 140)
                    .offset(x: -20, y: 40)
                
                // Central icon
                Image(systemName: "scope")
                    .font(.system(size: 64, weight: .light))
                    .foregroundColor(.appAccentPrimary)
            }
            .fadeSlideIn(delay: 0.2)
            
            Spacer()
            
            VStack(spacing: 16) {
                Text("Awareness")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                    .fadeSlideIn(delay: 0.4)
                
                Text("Productivity is not about doing more.\nIt's about doing what matters.")
                    .font(.system(size: 17))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .fadeSlideIn(delay: 0.6)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Page 2: Priority Thinking
struct OnboardingPage2: View {
    @State private var showBlocks = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Visual blocks representing time & focus
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    PriorityBlock(title: "Impact", subtitle: "What moves the needle", color: .appAccentPrimary, size: .large)
                        .scaleEffect(showBlocks ? 1 : 0.8)
                        .opacity(showBlocks ? 1 : 0)
                    
                    VStack(spacing: 12) {
                        PriorityBlock(title: "Focus", subtitle: "Deep work", color: .appAccentSecondary, size: .small)
                            .scaleEffect(showBlocks ? 1 : 0.8)
                            .opacity(showBlocks ? 1 : 0)
                        
                        PriorityBlock(title: "Rest", subtitle: "Recovery", color: .appTextMuted, size: .small)
                            .scaleEffect(showBlocks ? 1 : 0.8)
                            .opacity(showBlocks ? 1 : 0)
                    }
                }
                
                HStack(spacing: 12) {
                    PriorityBlock(title: "Urgent", subtitle: "Not always important", color: .orange.opacity(0.7), size: .medium)
                        .scaleEffect(showBlocks ? 1 : 0.8)
                        .opacity(showBlocks ? 1 : 0)
                    
                    PriorityBlock(title: "Routine", subtitle: "Maintenance", color: .appDividerColor, size: .medium)
                        .scaleEffect(showBlocks ? 1 : 0.8)
                        .opacity(showBlocks ? 1 : 0)
                }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: showBlocks)
            
            Spacer()
            
            VStack(spacing: 16) {
                Text("Priority Thinking")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                    .fadeSlideIn(delay: 0.4)
                
                Text("Learn to distinguish impact from urgency.\nNot everything urgent is important.")
                    .font(.system(size: 17))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .fadeSlideIn(delay: 0.6)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
        .onAppear {
            showBlocks = true
        }
    }
}

struct PriorityBlock: View {
    let title: String
    let subtitle: String
    let color: Color
    let size: BlockSize
    
    enum BlockSize {
        case small, medium, large
        
        var dimensions: (width: CGFloat, height: CGFloat) {
            switch self {
            case .small: return (120, 70)
            case .medium: return (150, 60)
            case .large: return (140, 152)
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.appTextPrimary)
            
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundColor(.appTextSecondary)
        }
        .frame(width: size.dimensions.width, height: size.dimensions.height)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Page 3: Weekly System
struct OnboardingPage3: View {
    @State private var animateDays = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Week visualization
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { index in
                        DayBlock(
                            day: dayName(index),
                            load: dayLoad(index),
                            isActive: animateDays
                        )
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.7)
                            .delay(Double(index) * 0.1),
                            value: animateDays
                        )
                    }
                }
                
                // Connection line
                HStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { index in
                        Rectangle()
                            .fill(Color.appAccentPrimary.opacity(0.3))
                            .frame(height: 2)
                            .scaleEffect(x: animateDays ? 1 : 0, anchor: .leading)
                            .animation(
                                .easeOut(duration: 0.4)
                                .delay(0.7 + Double(index) * 0.05),
                                value: animateDays
                            )
                    }
                }
                .padding(.horizontal, 24)
            }
            
            Spacer()
            
            VStack(spacing: 16) {
                Text("Weekly System")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                    .fadeSlideIn(delay: 0.4)
                
                Text("Days connect into weeks.\nBalance work and recovery for sustainability.")
                    .font(.system(size: 17))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .fadeSlideIn(delay: 0.6)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
        .onAppear {
            animateDays = true
        }
    }
    
    private func dayName(_ index: Int) -> String {
        let days = ["M", "T", "W", "T", "F", "S", "S"]
        return days[index]
    }
    
    private func dayLoad(_ index: Int) -> Double {
        let loads = [0.8, 0.6, 0.9, 0.5, 0.7, 0.3, 0.2]
        return loads[index]
    }
}

struct DayBlock: View {
    let day: String
    let load: Double
    let isActive: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            Text(day)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.appTextSecondary)
            
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appDividerColor)
                    .frame(width: 36, height: 80)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(loadColor)
                    .frame(width: 36, height: isActive ? 80 * load : 0)
            }
        }
        .opacity(isActive ? 1 : 0.3)
    }
    
    private var loadColor: Color {
        if load > 0.8 {
            return .orange
        } else if load > 0.5 {
            return .appAccentPrimary
        } else {
            return .appAccentSecondary
        }
    }
}

// MARK: - Page 4: Commitment
struct OnboardingPage4: View {
    let onComplete: () -> Void
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Commitment visual
            ZStack {
                Circle()
                    .stroke(Color.appAccentPrimary.opacity(0.2), lineWidth: 3)
                    .frame(width: 180, height: 180)
                
                Circle()
                    .trim(from: 0, to: showContent ? 1 : 0)
                    .stroke(Color.appAccentPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 180, height: 180)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.5).delay(0.3), value: showContent)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 56, weight: .light))
                    .foregroundColor(.appAccentPrimary)
                    .scaleEffect(showContent ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(1.5), value: showContent)
            }
            
            Spacer()
            
            VStack(spacing: 16) {
                Text("Ready to Begin")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                    .fadeSlideIn(delay: 0.4)
                
                Text("Structure brings clarity.\nClarity brings focus.\nFocus brings results.")
                    .font(.system(size: 17))
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .fadeSlideIn(delay: 0.6)
            }
            
            Spacer()
            
            Button(action: onComplete) {
                Text("Start Structuring My Time")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
            .pulseAnimation()
            .fadeSlideIn(delay: 0.8)
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .onAppear {
            showContent = true
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppViewModel())
}

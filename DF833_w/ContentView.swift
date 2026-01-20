//
//  ContentView.swift
//  DF833_w
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            if isLoading {
                // Launch Screen
                LaunchScreen()
            } else if !viewModel.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(viewModel)
                    .transition(.opacity)
            } else {
                HomeView()
                    .environmentObject(viewModel)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isLoading)
        .animation(.easeInOut(duration: 0.5), value: viewModel.hasCompletedOnboarding)
        .onAppear {
            // Simulate brief loading for smooth transition
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation {
                    isLoading = false
                }
            }
        }
    }
}

// MARK: - Launch Screen
struct LaunchScreen: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.appPrimaryBackground
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Abstract logo
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.appAccentPrimary, .appAccentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 100, height: 100)
                    
                    // Inner elements
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.appAccentPrimary)
                            .frame(width: 40, height: 8)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.appAccentSecondary)
                            .frame(width: 30, height: 8)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.appTextMuted)
                            .frame(width: 20, height: 8)
                    }
                }
                .scaleEffect(scale)
                .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

#Preview {
    ContentView()
}

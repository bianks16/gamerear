//
//  RootView.swift
//  GameRear
//
//  Flow coordinator: Splash → (first launch) Onboarding → Main.
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            GR.bg.ignoresSafeArea()

            if showSplash {
                SplashView(onFinished: {
                    withAnimation(.easeInOut(duration: 0.5)) { showSplash = false }
                })
                .transition(.opacity)
            } else {
                if hasCompletedOnboarding {
                    MainTabView()
                        .transition(.opacity)
                } else {
                    OnboardingView()
                        .transition(.opacity)
                }
            }
        }
    }
}

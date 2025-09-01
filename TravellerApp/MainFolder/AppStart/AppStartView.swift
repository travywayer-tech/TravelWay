//
//  AppStartVuew.swift
//  TravellerApp
//
//  Created by D K on 27.08.2025.
//

import SwiftUI

struct AppStartView: View {
    @State private var hasCompletedOnboarding: Bool = OnboardingManager.shared.hasCompletedOnboarding
    
    var body: some View {
        if hasCompletedOnboarding {
            MainTabView()
                .transition(.opacity.animation(.easeInOut(duration: 0.5)))
        } else {
            OnboardingView {
                withAnimation {
                    OnboardingManager.shared.hasCompletedOnboarding = true
                    self.hasCompletedOnboarding = true
                }
            }
        }
    }
}

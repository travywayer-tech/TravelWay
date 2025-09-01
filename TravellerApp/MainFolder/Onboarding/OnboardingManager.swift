//
//  OnboardingManager.swift
//  TravellerApp
//
//  Created by D K on 27.08.2025.
//

import Foundation

final class OnboardingManager {
    static let shared = OnboardingManager()
    
    private let userDefaultsKey = "hasCompletedOnboarding"
    
    var hasCompletedOnboarding: Bool {
        get {
            UserDefaults.standard.bool(forKey: userDefaultsKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: userDefaultsKey)
        }
    }
    
    private init() {}
}

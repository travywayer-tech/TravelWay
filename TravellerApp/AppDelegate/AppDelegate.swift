//
//  AppDelegate.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import UIKit
import SwiftUI
import OneSignalFramework

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    static var orientationLock: UIInterfaceOrientationMask = .portrait
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        AppDelegate.orientationLock
    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        letsgo()
        OneSignal.initialize("2ae3e676-e50c-4e4e-b944-d3bbfc37dbda", withLaunchOptions: launchOptions)
        OneSignal.Notifications.requestPermission({ accepted in
            print("User accepted notifications: \(accepted)")
        }, fallbackToSettings: true)

        return true
    }
    
    private func letsgo() {
        self.window = .init()
        let rootViewController = UIHostingController(rootView: AppStartView())
        self.window?.rootViewController = rootViewController
        self.window?.makeKeyAndVisible()
    }
}


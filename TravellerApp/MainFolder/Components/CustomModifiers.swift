//
//  CustomModifiers.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI

extension View {
    
    @ViewBuilder
    func hideListRowSeparator() -> some View {
        if #available(iOS 15.0, *) {
            self.listRowSeparator(.hidden)
        } else {
            // A common workaround for iOS 14
            self.onAppear {
                UITableView.appearance().separatorStyle = .none
            }
            .onDisappear {
                UITableView.appearance().separatorStyle = .singleLine
            }
        }
    }
    
    
    @ViewBuilder
    func hideListBackground() -> some View {
        if #available(iOS 16.0, *) {
            self.scrollContentBackground(.hidden)
        } else {
           self
        }
    }
    
    @ViewBuilder
    func innerShadow<S: Shape>(shape: S, color: Color, radius: CGFloat = 3, x: CGFloat = 1, y: CGFloat = 1) -> some View {
        if #available(iOS 16.0, *) {
            self.background(
                shape
                    .fill(Color.appBackground)
                  
            )
        } else {
            // Fallback for older iOS versions: a subtle outer shadow
            self
                .background(shape.fill(Color.appBackground))
                .shadow(color: color.opacity(0.5), radius: radius, x: x, y: y)
        }
    }
}
import SwiftUI

struct HideTabBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                hideTabBar()
            }
            .onDisappear {
                showTabBar()
            }
    }
    
    private func hideTabBar() {
        guard let tabBar = findTabBar() else { return }
        // Прячем без анимации, чтобы контент не дергался
        UIView.performWithoutAnimation {
            tabBar.isHidden = true
            tabBar.alpha = 0
            tabBar.setNeedsLayout()
            tabBar.layoutIfNeeded()
        }
        print("[HideTabBarModifier] TabBar hidden")
    }
    
    private func showTabBar() {
        guard let tabBar = findTabBar() else { return }
        // Показываем без анимации
        UIView.performWithoutAnimation {
            tabBar.isHidden = false
            tabBar.alpha = 1
            tabBar.setNeedsLayout()
            tabBar.layoutIfNeeded()
        }
        print("[HideTabBarModifier] TabBar shown")
    }
    
    private func findTabBar() -> UITabBar? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }),
              let tabBarController = window.rootViewController?.findTabBarController()
        else {
            print("[HideTabBarModifier] TabBarController not found")
            return nil
        }
        return tabBarController.tabBar
    }
}

// Расширение для UIViewController, чтобы рекурсивно искать TabBarController
private extension UIViewController {
    func findTabBarController() -> UITabBarController? {
        if let tabBarController = self as? UITabBarController {
            return tabBarController
        }
        for child in children {
            if let found = child.findTabBarController() {
                return found
            }
        }
        if let presented = presentedViewController?.findTabBarController() {
            return presented
        }
        return nil
    }
}

// Расширение для удобного применения
extension View {
    func customHideTabBar() -> some View {
        self.modifier(HideTabBarModifier())
    }
}

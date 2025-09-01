//
//  MainTabView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI

struct TabBarAppearanceModifier: ViewModifier {
    
    init() {
        if #available(iOS 16.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.appBackground)
            
            let normalAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.gray]
            let selectedAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor(Color.accent)]

            appearance.stackedLayoutAppearance.normal.iconColor = .gray
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttributes

            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.accent)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
    
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content
                .toolbarBackground(Color.appBackground, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
        } else {
            content
        }
    }
}

extension View {
    func setupTabBar() -> some View {
        self.modifier(TabBarAppearanceModifier())
    }
}

struct MainTabView: View {
    
    @State private var selectedTab = 0
    
    var body: some View {
            TabView(selection: $selectedTab) {
                NavigationView {
                    PlanView()
                }
                .tabItem {
                    Label("Plan", systemImage: "airplane.circle.fill")
                }
                .tag(0)
                
                NavigationView {
                    ChecklistView()
                }
                    .tabItem {
                        Label("Checklist", systemImage: "checklist")
                    }
                    .tag(1)
                
                WorldMapView()
                    .tabItem {
                        Label("Map", systemImage: "map.fill")
                    }
                    .tag(2)
                
                NavigationView {
                    NotesView()
                }
                    .tabItem {
                        Label("Notes", systemImage: "note.text")
                    }
                    .tag(3)
            }
        
        .accentColor(.accent)
        .setupTabBar()
    }
}


#Preview {
    MainTabView()
}

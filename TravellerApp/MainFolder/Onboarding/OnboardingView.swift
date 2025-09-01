//
//  OnboardingView.swift
//  TravellerApp
//
//  Created by D K on 27.08.2025.
//

import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void
    
    @State private var selection = 0
    private let pages: [OnboardingPage] = [
        OnboardingPage(imageName: "airplane", title: "Plan with AI", description: "Let our smart assistant create personalized travel itineraries for you in seconds."),
        OnboardingPage(imageName: "map.fill", title: "Visualize Your Journeys", description: "Mark visited countries on an interactive map and track your travel progress."),
        OnboardingPage(imageName: "checklist", title: "Pack Like a Pro", description: "Use smart packing lists, add your own items, and never forget a thing again."),
    ]
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack {
                TabView(selection: $selection) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(
                            page: pages[index],
                            isActive: selection == index // Передаем, активна ли страница
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Элементы управления внизу
                VStack(spacing: 20) {
                    PageIndicator(pageCount: pages.count, currentIndex: $selection)
                    
                    if selection == pages.count - 1 {
                        PrimaryButton(title: "Get Started", systemImage: "arrow.right", action: onComplete)
                            .transition(.opacity.combined(with: .scale))
                    } else {
                        PrimaryButton(title: "Next", systemImage: "chevron.right") {
                            withAnimation(.spring()) {
                                selection += 1
                            }
                        }
                    }
                }
                .animation(.spring(), value: selection) // Анимируем смену кнопки
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .foregroundColor(.primaryText)
    }
}

// MARK: - Components

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
}

private struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Image(systemName: page.imageName)
                .font(.system(size: 120, weight: .light))
                .foregroundColor(.accent)
                .shadow(color: Color.accent.opacity(0.4), radius: 15)
                // Анимация масштаба и появления
                .scaleEffect(isActive ? 1.0 : 0.7)
                .opacity(isActive ? 1.0 : 0.3)
            
            VStack(spacing: 15) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(page.description)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primaryText.opacity(0.8))
                    .padding(.horizontal)
            }
            // Анимация сдвига и появления для текста
            .opacity(isActive ? 1.0 : 0.0)
            .offset(y: isActive ? 0 : 30)
        }
        // Запускаем все анимации, когда меняется `isActive`
        .animation(.spring(response: 0.6, dampingFraction: 0.7, blendDuration: 0), value: isActive)
    }
}

private struct PageIndicator: View {
    let pageCount: Int
    @Binding var currentIndex: Int
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<pageCount, id: \.self) { index in
                Capsule()
                    .fill(currentIndex == index ? Color.accent : Color.gray.opacity(0.5))
                    .frame(width: currentIndex == index ? 30 : 10, height: 10)
            }
        }
        .animation(.spring(), value: currentIndex)
    }
}
#Preview {
    OnboardingView() {}
}

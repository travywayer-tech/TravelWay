//
//  PlanView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI
import RealmSwift

struct PlanView: View {
    @StateObject private var viewModel = PlanListViewModel()
    @State private var isShowingSettings = false
    
    var body: some View {
            ZStack(alignment: .bottomTrailing) {
                Color.appBackground.ignoresSafeArea()
                
                if viewModel.tripPlans.isEmpty {
                    EmptyPlanView()
                } else {
                    List {
                        ForEach(viewModel.tripPlans) { plan in
                            NavigationLink(destination: PlanDetailView(plan: plan).customHideTabBar()) {
                                TripPlanCardView(plan: plan)
                            }
                            .listRowBackground(Color.appBackground)
                            .hideListRowSeparator()
                        }
                        .onDelete(perform: viewModel.delete)
                    }
                    .listStyle(.plain)
                    .hideListBackground()
                    .background(Color.appBackground)
                }
                
                PrimaryButton(title: "Create Plan", systemImage: "plus") {
                    viewModel.isShowingCreateSheet = true
                }
                .padding()
            }
            .navigationTitle("Plan Your Trip")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { isShowingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                    }
                    .foregroundColor(.accent)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !viewModel.tripPlans.isEmpty {
                        EditButton()
                            .foregroundColor(.accent)
                    }
                }
            }
            .fullScreenCover(isPresented: $viewModel.isShowingCreateSheet) {
                CreatePlanView()
            }
            .fullScreenCover(isPresented: $isShowingSettings) {
                SettingsView()
            }
            .accentColor(.accent)

    }
}

struct TripPlanCardView: View {
    let plan: TripPlan
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(plan.destination)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)
            
            HStack {
                Image(systemName: "calendar")
                Text("\(plan.startDate, formatter: itemFormatter) - \(plan.endDate, formatter: itemFormatter)")
                Spacer()
                Image(systemName: plan.creationMethod == .ai ? "sparkles" : "hand.draw.fill")
            }
            .font(.subheadline)
            .foregroundColor(.primaryText.opacity(0.8))
        }
        .padding()
        .innerShadow(shape: RoundedRectangle(cornerRadius: 16), color: .white.opacity(0.1))
        .background(Color.blue.opacity(0.2))
        .cornerRadius(16)
        .innerShadow(color: .white, radius: 16, x: 0, y: 4, opacity: 0.8)
        
    }
    
    private let itemFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}


struct InnerShadow: ViewModifier {
    var color: Color = .black
    var radius: CGFloat = 5
    var offsetX: CGFloat = 0
    var offsetY: CGFloat = 2
    var opacity: Double = 0.3
    
    func body(content: Content) -> some View {
        content
            .overlay(
                content
                    .mask(
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.black.opacity(opacity), .clear]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .blur(radius: radius)
                            .offset(x: offsetX, y: offsetY)
                    )
                    .blendMode(.multiply)
            )
    }
}

extension View {
    func innerShadow(color: Color = .black,
                     radius: CGFloat = 5,
                     x: CGFloat = 0,
                     y: CGFloat = 2,
                     opacity: Double = 0.3) -> some View {
        self.modifier(
            InnerShadow(color: color,
                        radius: radius,
                        offsetX: x,
                        offsetY: y,
                        opacity: opacity)
        )
    }
}

struct EmptyPlanView: View {
    var body: some View {
        VStack(spacing: 20) {
            
            Spacer()
            HStack {
                Spacer()
                
                VStack {
                    Image(systemName: "compass.drawing")
                        .font(.system(size: 80))
                        .foregroundColor(.accent)
                    
                    Text("Start planning your next journey!")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
            
            
            Spacer()
        }
        .padding()
    }
}


//
//  AIPackingHelperView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI

struct AIPackingHelperView: View {
    @StateObject private var viewModel = AIPackingHelperViewModel()
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack {
                    if viewModel.isLoading {
                        ProgressView("Generating List...")
                            .progressViewStyle(CircularProgressViewStyle(tint: .accent))
                            .foregroundColor(.primaryText)
                            .frame(maxHeight: .infinity)
                        
                    } else if let generatedItems = viewModel.generatedItems {
                        GeneratedListView(items: generatedItems) {
                            viewModel.addGeneratedItemsToMainList()
                            presentationMode.wrappedValue.dismiss()
                        }
                    } else {
                        PlanSelectionView(plans: viewModel.tripPlans) { plan in
                            Task {
                                await viewModel.generateList(for: plan)
                            }
                        }
                    }
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .padding()
                    }
                }
                .navigationTitle("AI Packing Helper")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .foregroundColor(.accent)
                    }
                }
            }
        }
    }
}

struct PlanSelectionView: View {
    let plans: [TripPlan]
    var onSelect: (TripPlan) -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Which trip are you packing for?")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)
                .padding()
            
            if plans.isEmpty {
                Text("You don't have any saved trip plans yet.")
                    .foregroundColor(.primaryText.opacity(0.7))
                    .padding()
                    .frame(maxWidth: .infinity)
            } else {
                List {
                    ForEach(plans) { plan in
                        Button(action: { onSelect(plan) }) {
                            Text(plan.destination)
                                .foregroundColor(.primaryText)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
                .listStyle(.insetGrouped)
            }
        }
    }
}

struct GeneratedListView: View {
    let items: [String]
    var onAdd: () -> Void
    
    var body: some View {
        VStack {
            List {
                Section(header: Text("Suggested Items").foregroundColor(.accent)) {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .foregroundColor(.primaryText)
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
            }
            .listStyle(.insetGrouped)
            
            PrimaryButton(title: "Add to My Checklist", systemImage: "plus.app.fill", action: onAdd)
                .padding()
        }
    }
}

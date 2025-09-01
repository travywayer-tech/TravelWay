//
//  ChecklistView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import SwiftUI


struct ChecklistView: View {
    @StateObject private var viewModel = ChecklistViewModel()
    
    var body: some View {
       // NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    if viewModel.displayItems.isEmpty {
                        EmptyChecklistView()
                    } else {
                        List {
                            
                            ForEach(viewModel.displayItems) { item in
                                ChecklistItemRow(item: item) {
                                    viewModel.toggleItem(withId: item._id)
                                }
                            }
                            
                            .onDelete(perform: viewModel.deleteItems)
                            .listRowBackground(Color.appBackground)
                            .hideListRowSeparator()
                        }
                        .listStyle(.plain)
                    }
                    
                    AddItemView(newItemTitle: $viewModel.newItemTitle, action: viewModel.addItem)
                }
            }
            .navigationTitle("Packing Checklist")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !viewModel.displayItems.isEmpty {
                        Button {
                            viewModel.clearAll()

                        } label: {
                            Text("Clear All")
                                .foregroundColor(.red)
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.isShowingAIHelper = true
                    } label: {
                        HStack {
                            Text("Help Me Pack")
                            Image(systemName: "sparkles")
                        }
                        .foregroundColor(.accent)
                    }
                }
            }
            .sheet(isPresented: $viewModel.isShowingAIHelper) {
                AIPackingHelperView()
            }
        //}
    }
}

struct AddItemView: View {
    @Binding var newItemTitle: String
    var action: () -> Void
    
    var body: some View {
        HStack {
            CustomTextField(placeholder: "New item...", text: $newItemTitle)
            Button(action: action) {
                Image(systemName: "plus.circle.fill")
                    .font(.title)
                    .foregroundColor(.accent)
            }
            .disabled(newItemTitle.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
        .background(Color.appBackground.edgesIgnoringSafeArea(.bottom))
    }
}

struct ChecklistItemRow: View {
    let item: ChecklistItem
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isCompleted ? .accent : .primaryText)
                
                Text(item.title)
                    .strikethrough(item.isCompleted, color: .primaryText.opacity(0.7))
                    .foregroundColor(item.isCompleted ? .primaryText.opacity(0.7) : .primaryText)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct EmptyChecklistView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "suitcase.rolling.fill")
                .font(.system(size: 80))
                .foregroundColor(.accent)
            
            Text("Your packing list is empty")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Add items you need for your trip or let AI help you!")
                .font(.subheadline)
                .foregroundColor(.primaryText.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxHeight: .infinity)
    }
}

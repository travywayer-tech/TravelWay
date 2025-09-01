//
//  PlanDetailView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI

struct PlanDetailView: View {
    let plan: TripPlan
    @State private var isShowingEditSheet = false
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerView
                    
                    Divider().background(Color.accent.opacity(0.5))
                    
                    dailyPlansSection
                }
                .padding()
            }
        }
        .navigationTitle(plan.destination)
        .navigationBarTitleDisplayMode(.inline)
        .foregroundColor(.primaryText)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    isShowingEditSheet = true
                }
                .foregroundColor(.accent)
            }
        }
        .sheet(isPresented: $isShowingEditSheet) {
            EditPlanSheetView(plan: plan)
        }
    }
    
    @ViewBuilder
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(plan.destination)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            HStack {
                Image(systemName: "calendar")
                Text("\(plan.startDate, formatter: dateFormatter) - \(plan.endDate, formatter: dateFormatter)")
                Spacer()
                Image(systemName: plan.creationMethod == .ai ? "sparkles" : "hand.draw.fill")
                    .foregroundColor(.accent)
            }
            .font(.subheadline)
            .foregroundColor(.primaryText.opacity(0.8))

            if let notes = plan.notes, !notes.isEmpty {
                Text(notes)
                    .font(.body)
                    .padding(.top, 8)
            }
        }
    }
    
    @ViewBuilder
    private var dailyPlansSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Itinerary")
                .font(.title2)
                .fontWeight(.bold)
            
            if plan.dailyPlans.isEmpty {
                Text("No daily plans have been added yet.")
                    .foregroundColor(.primaryText.opacity(0.7))
                    .padding()
                    .frame(maxWidth: .infinity)
            } else {
                ForEach(plan.dailyPlans.sorted(byKeyPath: "dayNumber")) { dailyPlan in
                    DailyPlanCard(dailyPlan: dailyPlan)
                }
            }
        }
    }
}

struct DailyPlanCard: View {
    let dailyPlan: DailyPlan
    
    private var dayHeaderFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            VStack(alignment: .leading) {
                Text("Day \(dailyPlan.dayNumber)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.accent)
                Text(dayHeaderFormatter.string(from: dailyPlan.date))
                    .font(.subheadline)
                    .foregroundColor(.primaryText)
            }
            
            if let summary = dailyPlan.summary, !summary.isEmpty {
                Text(summary)
                    .font(.body)
                    .italic()
                    .foregroundColor(.primaryText.opacity(0.9))
                    .padding(.bottom, 5)
            }
            
            VStack(alignment: .leading, spacing: 16) {
                ForEach(dailyPlan.activities) { activity in
                    ActivityRowView(activity: activity)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ActivityRowView: View {
    let activity: Activity
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(activity.title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primaryText)
            
            if let time = activity.time {
                InfoRow(icon: "clock.fill", text: timeFormatter.string(from: time))
            }
            
            if let location = activity.location, !location.isEmpty {
                 InfoRow(icon: "mappin.and.ellipse", text: location)
            }

            if let description = activity.descriptionText, !description.isEmpty {
                Text(description)
                    .font(.footnote)
                    .foregroundColor(.primaryText.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 28)
            }
            
            if activity.estimatedCost > 0 {
                 InfoRow(icon: "dollarsign.circle.fill", text: String(format: "%.2f (estimated)", activity.estimatedCost))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct InfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accent)
                .frame(width: 16, alignment: .center)
            Text(text)
                .foregroundColor(.primaryText.opacity(0.9))
        }
        .font(.subheadline)
    }
}

struct EditPlanSheetView: View {
    @Environment(\.presentationMode) var presentationMode
    let plan: TripPlan
    
    var body: some View {
        NavigationView {
            ManualPlanFormView(viewModel: ManualPlanViewModel(plan: plan)) {
                presentationMode.wrappedValue.dismiss()
            }
            .navigationTitle("Edit Plan")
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

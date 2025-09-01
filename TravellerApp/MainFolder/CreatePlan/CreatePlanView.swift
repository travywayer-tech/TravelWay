import SwiftUI

struct CreatePlanView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = CreatePlanViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Picker("Creation Mode", selection: $viewModel.creationMode) {
                        Text("AI Assistant").tag(CreatePlanViewModel.CreationMode.ai)
                        Text("Manual").tag(CreatePlanViewModel.CreationMode.manual)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    .background(Color.appBackground)

                    switch viewModel.creationMode {
                    case .ai:
                        AIPlanFormView() {
                            presentationMode.wrappedValue.dismiss()
                        }
                            .environmentObject(viewModel)
                    case .manual:
                        ManualPlanFormView(viewModel: ManualPlanViewModel()) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
            .navigationTitle("New Trip Plan")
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

struct ManualPlanFormView: View {
    @ObservedObject var viewModel: ManualPlanViewModel
    var onSave: () -> Void
    
    private var headerDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CustomTextField(placeholder: "Destination", text: $viewModel.destination)
                
                HStack {
                    Spacer()

                    DatePicker("From", selection: $viewModel.startDate, displayedComponents: .date)
                    DatePicker("To", selection: $viewModel.endDate, in: viewModel.startDate..., displayedComponents: .date)
                        .frame(width: 155)
                }
                .foregroundColor(.primaryText)
                
                CustomTextField(placeholder: "General Notes (optional)", text: $viewModel.notes)
                
                ForEach($viewModel.dailyPlans) { $day in
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Day \(day.dayNumber): \(headerDateFormatter.string(from: day.date))")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primaryText)
                        
                        CustomTextField(placeholder: "Day Summary (e.g., Exploring Shibuya)", text: $day.summary)
                        
                        ForEach(day.activities.indices, id: \.self) { activityIndex in
                            ActivityInputView(activity: $day.activities[activityIndex])
                        }
                        .onDelete { offsets in
                            if let dayIndex = viewModel.dailyPlans.firstIndex(where: { $0.id == day.id }) {
                                viewModel.removeActivity(in: dayIndex, at: offsets)
                            }
                        }
                        
                        Button(action: {
                            if let dayIndex = viewModel.dailyPlans.firstIndex(where: { $0.id == day.id }) {
                                viewModel.addActivity(to: dayIndex)
                            }
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Activity")
                            }
                            .foregroundColor(.accent)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                }
                
                PrimaryButton(title: "Save Plan", systemImage: "checkmark") {
                    viewModel.savePlan()
                    onSave()
                }
                .disabled(!viewModel.isFormValid)
                .opacity(viewModel.isFormValid ? 1.0 : 0.5)
            }
            .padding()
        }
    }
}

struct AIPlanFormView: View {
    @EnvironmentObject var viewModel: CreatePlanViewModel
    @Environment(\.presentationMode) var presentationMode
    var dismiss: () -> ()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                if let plan = viewModel.generatedPlan {
                    GeneratedPlanPreviewView(plan: plan) {
                        dismiss()
                    }
                } else {
                    formContent
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .padding()
        }
        .animation(.default, value: viewModel.generatedPlan)
        .animation(.default, value: viewModel.isLoading)
        .animation(.default, value: viewModel.errorMessage)
    }
    
    @ViewBuilder
    private var formContent: some View {
        CustomTextField(placeholder: "Destination (e.g., Tokyo, Japan)", text: $viewModel.destination)
        
        Stepper("Number of Days: \(viewModel.numberOfDays)", value: $viewModel.numberOfDays, in: 1...30)
            .foregroundColor(.primaryText)
        
        Text("Budget Level").fontWeight(.semibold).foregroundColor(.primaryText)
        Picker("Budget", selection: $viewModel.budgetLevel) {
            Text("Low").tag(AIPlanRequest.BudgetLevel.low)
            Text("Medium").tag(AIPlanRequest.BudgetLevel.medium)
            Text("High").tag(AIPlanRequest.BudgetLevel.high)
        }
        .pickerStyle(.segmented)
        
        Text("Interests").fontWeight(.semibold).foregroundColor(.primaryText)
        InterestGridView(selectedInterests: $viewModel.selectedInterests)
        
        CustomTextField(placeholder: "Custom Interests (optional)", text: $viewModel.customInterests)
        CustomTextField(placeholder: "Additional Notes (optional)", text: $viewModel.additionalNotes)
        
        Spacer()

        if viewModel.isLoading {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .accent))
                .frame(maxWidth: .infinity, alignment: .center)
        } else {
            PrimaryButton(title: "Generate Plan", systemImage: "sparkles") {
                Task {
                    await viewModel.generatePlan()
                }
            }
            .disabled(!viewModel.isGenerationFormValid)
            .opacity(viewModel.isGenerationFormValid ? 1.0 : 0.5)
        }
    }
}

struct GeneratedPlanPreviewView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var viewModel: CreatePlanViewModel
    let plan: TripPlan
    var dismiss: () -> ()
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Generated Plan for \(plan.destination)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)
                .padding(.bottom)
            
            ScrollView {
                ForEach(plan.dailyPlans) { dailyPlan in
                    DisclosureGroup(
                        content: {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(dailyPlan.activities) { activity in
                                    VStack(alignment: .leading) {
                                        Text(activity.title).fontWeight(.bold)
                                        Text(activity.descriptionText ?? "").font(.caption).opacity(0.8)
                                    }
                                    .padding(.leading)
                                    .padding(.vertical, 4)
                                }
                            }
                        },
                        label: {
                            Text("Day \(dailyPlan.dayNumber): \(dailyPlan.summary ?? "")")
                                .fontWeight(.semibold)
                        }
                    )
                    .accentColor(.accent)
                    .foregroundColor(.primaryText)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(10)
                }
            }
            
            HStack {
                PrimaryButton(title: "Generate Again") {
                    viewModel.generatedPlan = nil
                }
                
                PrimaryButton(title: "Save Plan", systemImage: "checkmark") {
                    viewModel.saveGeneratedPlan()
                    dismiss()
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .padding(.top)
        }
    }
}

struct ActivityInputView: View {
    @Binding var activity: ManualPlanViewModel.EditableActivity
    
    var body: some View {
        VStack(spacing: 8) {
            CustomTextField(placeholder: "Activity Title (e.g., Visit Tokyo Tower)", text: $activity.title)
            DatePicker("Time", selection: $activity.time, displayedComponents: .hourAndMinute)
                .foregroundColor(.primaryText.opacity(0.8))
            CustomTextField(placeholder: "Location (optional)", text: $activity.location)
            CustomTextField(placeholder: "Description (optional)", text: $activity.descriptionText)
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct InterestGridView: View {
    @Binding var selectedInterests: Set<AIPlanRequest.Interest>
    private let interests: [AIPlanRequest.Interest] = [.culture, .nature, .food, .adventure, .relaxation, .shopping]
    private let columns = [GridItem(.adaptive(minimum: 100))]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(interests, id: \.self) { interest in
                Button(action: {
                    if selectedInterests.contains(interest) {
                        selectedInterests.remove(interest)
                    } else {
                        selectedInterests.insert(interest)
                    }
                }) {
                    Text(interest.rawValue)
                        .fontWeight(.medium)
                        .foregroundColor(selectedInterests.contains(interest) ? .appBackground : .accent)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(selectedInterests.contains(interest) ? Color.accent : Color.clear)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.accent, lineWidth: 1.5)
                        )
                }
            }
        }
    }
}

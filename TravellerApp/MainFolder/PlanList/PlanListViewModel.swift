//
//  PlanListViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import RealmSwift
import Combine

@MainActor
final class PlanListViewModel: ObservableObject {
    @Published var tripPlans: Results<TripPlan>
    @Published var isShowingCreateSheet = false
    
    private var notificationToken: NotificationToken?
    private let storageManager = StorageManager.shared
    
    init() {
        self.tripPlans = storageManager.fetchTripPlans()
        setupObserver()
    }
    
    deinit {
        notificationToken?.invalidate()
    }
    
    private func setupObserver() {
        notificationToken = tripPlans.observe { [weak self] _ in
            self?.objectWillChange.send()
        }
    }
    
    func delete(at offsets: IndexSet) {
        offsets.forEach { index in
            let planToDelete = tripPlans[index]
            storageManager.deleteTripPlan(withId: planToDelete._id)
        }
    }
}

@MainActor
final class CreatePlanViewModel: ObservableObject {
    enum CreationMode {
        case ai, manual
    }

    @Published var creationMode: CreationMode = .ai
    
    @Published var destination = ""
    @Published var numberOfDays = 7
    @Published var budgetLevel: AIPlanRequest.BudgetLevel = .medium
    @Published var selectedInterests = Set<AIPlanRequest.Interest>()
    @Published var customInterests = ""
    @Published var additionalNotes = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var generatedPlan: TripPlan?
    
    private let geminiService = GeminiService()
    private let storageManager = StorageManager.shared
    
    var isGenerationFormValid: Bool {
        !destination.trimmingCharacters(in: .whitespaces).isEmpty && numberOfDays > 0
    }
    
    func generatePlan() async {
        guard isGenerationFormValid else { return }
        
        isLoading = true
        errorMessage = nil
        generatedPlan = nil
        
        let request = AIPlanRequest(
            destination: destination,
            numberOfDays: numberOfDays,
            budgetLevel: budgetLevel,
            interests: Array(selectedInterests),
            customInterests: customInterests,
            additionalNotes: additionalNotes
        )
        
        do {
            let plan = try await geminiService.generatePlan(request: request)
            self.generatedPlan = plan
        } catch {
            if let geminiError = error as? GeminiError {
                self.errorMessage = geminiError.errorDescription
            } else {
                self.errorMessage = error.localizedDescription
            }
        }
        
        isLoading = false
    }
    
    func saveGeneratedPlan() {
        guard let plan = generatedPlan else { return }
        storageManager.saveTripPlan(plan)
    }
}

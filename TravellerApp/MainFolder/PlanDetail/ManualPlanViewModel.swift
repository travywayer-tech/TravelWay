//
//  ManualPlanViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//
import Foundation
import Combine
import RealmSwift

@MainActor
final class ManualPlanViewModel: ObservableObject {
    
    struct EditableActivity: Identifiable {
        let id = UUID()
        var title: String = ""
        var time: Date = Date()
        var descriptionText: String = ""
        var location: String = ""
    }
    
    struct EditableDailyPlan: Identifiable {
        let id = UUID()
        var date: Date
        var dayNumber: Int = 1
        var summary: String = ""
        var activities: [EditableActivity] = [EditableActivity()]
    }
    
    @Published var destination: String = ""
    @Published var startDate: Date = Date()
    @Published var endDate: Date = Calendar.current.date(byAdding: .day, value: 6, to: Date()) ?? Date()
    @Published var notes: String = ""
    @Published var dailyPlans: [EditableDailyPlan] = []
    
    private var cancellables = Set<AnyCancellable>()
    private let storageManager = StorageManager.shared
    private var planToUpdate: ThreadSafeReference<TripPlan>?
    
    var isFormValid: Bool {
        !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !dailyPlans.isEmpty
    }
    
    var navigationTitle: String {
        planToUpdate == nil ? "New Manual Plan" : "Edit Plan"
    }
    
    init() {
        setupDateRangeObserver()
        updateDaysBasedOnDateRange()
    }
    
    init(plan: TripPlan) {
        self.planToUpdate = ThreadSafeReference(to: plan)
        self.destination = plan.destination
        self.startDate = plan.startDate
        self.endDate = plan.endDate
        self.notes = plan.notes ?? ""
        
        self.dailyPlans = plan.dailyPlans.sorted(by: { $0.dayNumber < $1.dayNumber }).map { dailyPlan in
            let editableActivities = Array(dailyPlan.activities.map { activity in // <<-- ИСПРАВЛЕНИЕ ЗДЕСЬ
                EditableActivity(title: activity.title,
                                 time: activity.time ?? dailyPlan.date,
                                 descriptionText: activity.descriptionText ?? "",
                                 location: activity.location ?? "")
            })
            return EditableDailyPlan(date: dailyPlan.date,
                                     dayNumber: dailyPlan.dayNumber,
                                     summary: dailyPlan.summary ?? "",
                                     activities: editableActivities.isEmpty ? [EditableActivity()] : editableActivities)
        }
        
        setupDateRangeObserver()
    }
    
    private func setupDateRangeObserver() {
        Publishers.CombineLatest($startDate, $endDate)
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.updateDaysBasedOnDateRange()
            }
            .store(in: &cancellables)
    }
    
    private func updateDaysBasedOnDateRange() {
        let calendar = Calendar.current
        guard let endDateValue = calendar.startOfDay(for: endDate) as Date?,
              let startDateValue = calendar.startOfDay(for: startDate) as Date?,
              endDateValue >= startDateValue else {
            dailyPlans = []
            return
        }
        
        let components = calendar.dateComponents([.day], from: startDateValue, to: endDateValue)
        let numberOfDays = (components.day ?? 0) + 1
        
        var newDailyPlans: [EditableDailyPlan] = []
        for i in 0..<numberOfDays {
            guard let date = calendar.date(byAdding: .day, value: i, to: startDateValue) else { continue }
            
            if let existingPlan = dailyPlans.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
                var plan = existingPlan
                plan.dayNumber = i + 1
                newDailyPlans.append(plan)
            } else {
                newDailyPlans.append(EditableDailyPlan(date: date, dayNumber: i + 1))
            }
        }
        self.dailyPlans = newDailyPlans.sorted { $0.dayNumber < $1.dayNumber }
    }
    
    func addActivity(to dayIndex: Int) {
        guard dailyPlans.indices.contains(dayIndex) else { return }
        dailyPlans[dayIndex].activities.append(EditableActivity())
    }
    
    func removeActivity(in dayIndex: Int, at offsets: IndexSet) {
        guard dailyPlans.indices.contains(dayIndex) else { return }
        dailyPlans[dayIndex].activities.remove(atOffsets: offsets)
    }
    
    func savePlan() {
        guard isFormValid else { return }
        
        if let planRef = planToUpdate {
            updateExistingPlan(planRef: planRef)
        } else {
            createNewPlan()
        }
    }
    
    private func createNewPlan() {
        let newTripPlan = TripPlan()
        populate(plan: newTripPlan)
        storageManager.saveTripPlan(newTripPlan)
    }
    
    private func updateExistingPlan(planRef: ThreadSafeReference<TripPlan>) {
        let realm = try! Realm()
        guard let plan = realm.resolve(planRef) else { return }
        
        try! realm.write {
            realm.delete(plan.dailyPlans.flatMap { $0.activities })
            realm.delete(plan.dailyPlans)
            populate(plan: plan)
        }
    }
    
    private func populate(plan: TripPlan) {
        plan.destination = destination
        plan.startDate = startDate
        plan.endDate = endDate
        plan.notes = notes.isEmpty ? nil : notes
        plan.creationMethod = .manual
        
        for editableDay in dailyPlans {
            let newDailyPlan = DailyPlan()
            newDailyPlan.dayNumber = editableDay.dayNumber
            newDailyPlan.date = editableDay.date
            newDailyPlan.summary = editableDay.summary.isEmpty ? nil : editableDay.summary
            
            for editableActivity in editableDay.activities where !editableActivity.title.isEmpty {
                let newActivity = Activity()
                newActivity.title = editableActivity.title
                newActivity.time = editableActivity.time
                newActivity.descriptionText = editableActivity.descriptionText.isEmpty ? nil : editableActivity.descriptionText
                newActivity.location = editableActivity.location.isEmpty ? nil : editableActivity.location
                newDailyPlan.activities.append(newActivity)
            }
            plan.dailyPlans.append(newDailyPlan)
        }
    }
}

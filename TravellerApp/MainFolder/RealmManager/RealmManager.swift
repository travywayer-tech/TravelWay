//
//  RealmManager.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import RealmSwift
import MapKit


final class StorageManager {
    
    static let shared = StorageManager()
    
    private let realm: Realm
    
    private init() {
        do {
            realm = try Realm()
        } catch {
            fatalError("Failed to initialize Realm: \(error)")
        }
    }
    
    func saveTripPlan(_ plan: TripPlan) {
        do {
            try realm.write {
                realm.add(plan, update: .modified)
            }
        } catch {
            print("Error saving trip plan: \(error)")
        }
    }
    
    func fetchTripPlans() -> Results<TripPlan> {
        return realm.objects(TripPlan.self).sorted(byKeyPath: "startDate", ascending: false)
    }
    
    func deleteTripPlan(withId id: ObjectId) {
        guard let planToDelete = realm.object(ofType: TripPlan.self, forPrimaryKey: id) else {
            print("Trip plan with id \(id) not found.")
            return
        }
        
        do {
            try realm.write {
                realm.delete(planToDelete.dailyPlans.flatMap { $0.activities })
                realm.delete(planToDelete.dailyPlans)
                realm.delete(planToDelete)
            }
        } catch {
            print("Error deleting trip plan: \(error)")
        }
    }
    
    func fetchChecklistItems() -> Results<ChecklistItem> {
        return realm.objects(ChecklistItem.self).sorted(byKeyPath: "createdAt")
    }
    
    func addChecklistItem(title: String) {
        let newItem = ChecklistItem()
        newItem.title = title
        
        do {
            try realm.write {
                realm.add(newItem)
            }
        } catch {
            print("Error adding checklist item: \(error)")
        }
    }
    
    func addChecklistItems(titles: [String]) {
        do {
            try realm.write {
                for title in titles {
                    let newItem = ChecklistItem()
                    newItem.title = title
                    realm.add(newItem)
                }
            }
        } catch {
            print("Error adding multiple checklist items: \(error)")
        }
    }
    
    func toggleChecklistItem(withId id: ObjectId) {
        guard let item = realm.object(ofType: ChecklistItem.self, forPrimaryKey: id) else { return }
        
        do {
            try realm.write {
                item.isCompleted.toggle()
            }
        } catch {
            print("Error toggling checklist item: \(error)")
        }
    }
    
    func deleteChecklistItems(withIDs ids: [ObjectId]) {
        do {
            try realm.write {
                let itemsToDelete = realm.objects(ChecklistItem.self).filter("_id IN %@", ids)
                realm.delete(itemsToDelete)
            }
        } catch {
            print("Error deleting checklist items by ID: \(error)")
        }
    }
    
    
    func deleteAllChecklistItems() {
        let allItems = realm.objects(ChecklistItem.self)
        do {
            try realm.write {
                realm.delete(allItems)
            }
        } catch {
            print("Error deleting all checklist items: \(error)")
        }
    }
    
    func fetchCountryMarkers() -> Results<CountryMarker> {
        return realm.objects(CountryMarker.self)
    }
    
    func updateCountryMarker(id: String, name: String, coordinate: CLLocationCoordinate2D, status: VisitStatus) {
        do {
            try realm.write {
                if let existingMarker = realm.object(ofType: CountryMarker.self, forPrimaryKey: id) {
                    existingMarker.status = status
                } else {
                    let newMarker = CountryMarker()
                    newMarker._id = id
                    newMarker.name = name
                    newMarker.latitude = coordinate.latitude
                    newMarker.longitude = coordinate.longitude
                    newMarker.status = status
                    realm.add(newMarker)
                }
            }
        } catch {
            print("Error updating country marker: \(error)")
        }
    }
    
    func deleteCountryMarker(id: String) {
        guard let markerToDelete = realm.object(ofType: CountryMarker.self, forPrimaryKey: id) else { return }
        do {
            try realm.write {
                realm.delete(markerToDelete)
            }
        } catch {
            print("Error deleting country marker: \(error)")
        }
    }
    
    func fetchQuickNotes() -> Results<QuickNote> {
        return realm.objects(QuickNote.self).sorted(byKeyPath: "createdAt", ascending: false)
    }
    
    func saveQuickNote(id: ObjectId? = nil, text: String) {
        do {
            try realm.write {
                if let id = id, let noteToUpdate = realm.object(ofType: QuickNote.self, forPrimaryKey: id) {
                    noteToUpdate.text = text
                } else {
                    let newNote = QuickNote()
                    newNote.text = text
                    realm.add(newNote)
                }
            }
        } catch {
            print("Error saving quick note: \(error)")
        }
    }
    
    func deleteQuickNote(withId id: ObjectId) {
        guard let noteToDelete = realm.object(ofType: QuickNote.self, forPrimaryKey: id) else { return }
        do {
            try realm.write {
                realm.delete(noteToDelete)
            }
        } catch {
            print("Error deleting quick note: \(error)")
        }
    }
    
    func fetchMiniGoals() -> Results<MiniGoal> {
        return realm.objects(MiniGoal.self).sorted(byKeyPath: "createdAt", ascending: false)
    }
    
    func saveMiniGoal(id: ObjectId? = nil, text: String) {
        do {
            try realm.write {
                if let id = id, let goalToUpdate = realm.object(ofType: MiniGoal.self, forPrimaryKey: id) {
                    goalToUpdate.text = text
                } else {
                    let newGoal = MiniGoal()
                    newGoal.text = text
                    realm.add(newGoal)
                }
            }
        } catch {
            print("Error saving mini goal: \(error)")
        }
    }
    
    func toggleMiniGoal(withId id: ObjectId) {
        guard let goalToUpdate = realm.object(ofType: MiniGoal.self, forPrimaryKey: id) else { return }
        do {
            try realm.write {
                goalToUpdate.isCompleted.toggle()
            }
        } catch {
            print("Error toggling mini goal: \(error)")
        }
    }
    
    func deleteMiniGoal(withId id: ObjectId) {
        guard let goalToDelete = realm.object(ofType: MiniGoal.self, forPrimaryKey: id) else { return }
        do {
            try realm.write {
                realm.delete(goalToDelete)
            }
        } catch {
            print("Error deleting mini goal: \(error)")
        }
    }
    
    func deleteAllData() {
        do {
            try realm.write {
                realm.deleteAll()
                print("All data has been successfully deleted.")
            }
        } catch {
            print("Error deleting all data from Realm: \(error)")
        }
    }
}

//
//  RealmModels.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import RealmSwift
import MapKit

enum CreationMethod: String, PersistableEnum {
    case manual
    case ai
}

final class TripPlan: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var destination: String = ""
    @Persisted var startDate: Date = Date()
    @Persisted var endDate: Date = Date()
    @Persisted var budget: Double = 0.0
    @Persisted var notes: String?
    @Persisted var creationMethod: CreationMethod = .manual
    @Persisted var dailyPlans = List<DailyPlan>()
}

final class DailyPlan: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var dayNumber: Int = 1
    @Persisted var date: Date = Date()
    @Persisted var summary: String?
    @Persisted var activities = List<Activity>()
    @Persisted(originProperty: "dailyPlans") var tripPlan: LinkingObjects<TripPlan>
}

final class Activity: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var title: String = ""
    @Persisted var time: Date?
    @Persisted var descriptionText: String?
    @Persisted var location: String?
    @Persisted var estimatedCost: Double = 0.0
    @Persisted(originProperty: "activities") var dailyPlan: LinkingObjects<DailyPlan>
}

final class ChecklistItem: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var title: String = ""
    @Persisted var isCompleted: Bool = false
    @Persisted var createdAt: Date = Date()
}

enum VisitStatus: String, PersistableEnum {
    case visited = "Visited"
    case wantToVisit = "Want to Visit"
}

final class CountryMarker: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String 
    @Persisted var name: String = ""
    @Persisted var latitude: Double = 0.0
    @Persisted var longitude: Double = 0.0
    @Persisted var status: VisitStatus = .visited
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}


final class QuickNote: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var text: String = ""
    @Persisted var createdAt: Date = Date()
}

final class MiniGoal: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var text: String = ""
    @Persisted var createdAt: Date = Date()
    @Persisted var isCompleted: Bool = false
}

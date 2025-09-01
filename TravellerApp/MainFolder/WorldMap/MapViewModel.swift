//
//  MapViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import MapKit
import RealmSwift
import Combine

struct TappedCountryInfo {
    let id: String
    let name: String
    let coordinate: CLLocationCoordinate2D
}

@MainActor
final class MapViewModel: ObservableObject {
    @Published var markers: Results<CountryMarker>
    @Published var isShowingStatusSelector = false
    @Published var isGeocoding = false
    @Published var selectedCountryInfo: TappedCountryInfo?
    
    private var notificationToken: NotificationToken?
    private let storageManager = StorageManager.shared
    private let geocoder = CLGeocoder()
    
    var visitedCount: Int {
        markers.filter("status == %@", VisitStatus.visited.rawValue).count
    }
    
    init() {
        self.markers = storageManager.fetchCountryMarkers()
        notificationToken = markers.observe { [weak self] _ in
            self?.objectWillChange.send()
        }
    }
    
    deinit {
        notificationToken?.invalidate()
    }
    
    func handleMapTap(at coordinate: CLLocationCoordinate2D) {
        guard !isGeocoding else { return }
        isGeocoding = true
        
        geocoder.reverseGeocodeLocation(CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)) { [weak self] (placemarks, error) in
            
            DispatchQueue.main.async {
                self?.isGeocoding = false
                guard let self = self else { return }
                
                guard let placemark = placemarks?.first,
                      let countryName = placemark.country,
                      let countryCode = placemark.isoCountryCode else {
                    print("Could not determine country for these coordinates.")
                    return
                }
                
                self.selectedCountryInfo = TappedCountryInfo(id: countryCode, name: countryName, coordinate: coordinate)
                self.isShowingStatusSelector = true
            }
        }
    }
    
    func setCountryStatus(to status: VisitStatus) {
        guard let info = selectedCountryInfo else { return }
        storageManager.updateCountryMarker(id: info.id, name: info.name, coordinate: info.coordinate, status: status)
    }
    
    func clearSelectedCountry() {
        guard let info = selectedCountryInfo else { return }
        storageManager.deleteCountryMarker(id: info.id)
    }
}

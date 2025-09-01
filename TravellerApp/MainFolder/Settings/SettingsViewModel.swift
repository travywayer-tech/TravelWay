//
//  SettingsViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var isShowingDeleteAlert = false
    
    private let storageManager = StorageManager.shared
    
    func deleteAllData() {
        storageManager.deleteAllData()
    }
}

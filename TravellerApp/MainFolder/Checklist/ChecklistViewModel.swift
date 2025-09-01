//
//  ChecklistViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import RealmSwift
import Combine

@MainActor
final class ChecklistViewModel: ObservableObject {
    // Эта коллекция видна ТОЛЬКО для View. Она стабильна.
    @Published var displayItems: [ChecklistItem] = []
    
    @Published var newItemTitle = ""
    @Published var isShowingAIHelper = false
    
    // Это "живая" коллекция от Realm. Мы скрываем ее от View.
    private var liveItems: Results<ChecklistItem>
    private var notificationToken: NotificationToken?
    private let storageManager = StorageManager.shared
    
    init() {
        self.liveItems = storageManager.fetchChecklistItems()
        setupObserver()
        // Первоначальная синхронизация
        updateDisplayItems()
    }
    
    deinit {
        notificationToken?.invalidate()
    }
    
    /// Настраивает наблюдение за изменениями в базе данных.
    private func setupObserver() {
        notificationToken = liveItems.observe { [weak self] _ in
            // Как только Realm сообщает об изменении, мы обновляем наш стабильный массив.
            self?.updateDisplayItems()
        }
    }
    
    /// Создает стабильную копию для отображения в UI.
    private func updateDisplayItems() {
        // .freeze() здесь для дополнительной потокобезопасности,
        // а Array() - для создания обычного массива.
        self.displayItems = Array(self.liveItems.freeze())
    }
    
    func addItem() {
        let trimmedTitle = newItemTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }
        // Мы изменяем Realm, а observer сделает все остальное.
        storageManager.addChecklistItem(title: trimmedTitle)
        newItemTitle = ""
    }
    
    func toggleItem(withId id: ObjectId) {
        storageManager.toggleChecklistItem(withId: id)
    }
    
    /// Этот метод теперь абсолютно безопасен, так как он работает со стабильным массивом.
    func deleteItems(at offsets: IndexSet) {
        let idsToDelete = offsets.map { self.displayItems[$0]._id }
        storageManager.deleteChecklistItems(withIDs: idsToDelete)
    }
    
    func clearAll() {
        storageManager.deleteAllChecklistItems()
    }
}

import Foundation
import RealmSwift
import Combine

@MainActor
final class AIPackingHelperViewModel: ObservableObject {
    // Эта коллекция создается на главном потоке и безопасна для использования в View
    @Published var tripPlans: [TripPlan] = []
    
    @Published var generatedItems: [String]?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let storageManager = StorageManager.shared
    private let geminiService = GeminiService()
    
    init() {
        // Мы "замораживаем" объекты, чтобы сделать их потокобезопасными для чтения
        self.tripPlans = Array(storageManager.fetchTripPlans().freeze())
    }
    
    // << --- ИЗМЕНЕНИЕ ЗДЕСЬ --- >>
    // Функция по-прежнему принимает TripPlan, так как вызывается с главного потока
    func generateList(for plan: TripPlan) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Перед вызовом async-метода, который уйдет в фон,
            // мы извлекаем нужные данные. Теперь в сервис передаются
            // простые, потокобезопасные типы.
            let items = try await geminiService.generatePackingList(
                destination: plan.destination,
                startDate: plan.startDate,
                endDate: plan.endDate
            )
            self.generatedItems = items
        } catch {
            self.errorMessage = "Failed to generate list: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func addGeneratedItemsToMainList() {
        guard let items = generatedItems, !items.isEmpty else { return }
        storageManager.addChecklistItems(titles: items)
    }
}

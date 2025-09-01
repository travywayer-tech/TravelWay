import Foundation
import RealmSwift
import Combine

enum SheetType: Identifiable, Equatable {
    case newNote
    case editNote(QuickNote)
    case newGoal
    case editGoal(MiniGoal)
    
    var id: String {
        switch self {
        case .newNote: return "newNote"
        case .editNote(let note): return "editNote-\(note._id)"
        case .newGoal: return "newGoal"
        case .editGoal(let goal): return "editGoal-\(goal._id)"
        }
    }
}

@MainActor
final class NotesViewModel: ObservableObject {
    @Published var notes: [QuickNote] = []
    @Published var goals: [MiniGoal] = []
    @Published var sheetType: SheetType?
    
    private var liveNotes: Results<QuickNote>
    private var liveGoals: Results<MiniGoal>
    private var notesToken: NotificationToken?
    private var goalsToken: NotificationToken?
    private let storageManager = StorageManager.shared
    
    init() {
        self.liveNotes = storageManager.fetchQuickNotes()
        self.liveGoals = storageManager.fetchMiniGoals()
        
        setupObservers()
        updateDisplayCollections()
    }
    
    deinit {
        notesToken?.invalidate()
        goalsToken?.invalidate()
    }
    
    private func setupObservers() {
        notesToken = liveNotes.observe { [weak self] _ in self?.updateDisplayCollections() }
        goalsToken = liveGoals.observe { [weak self] _ in self?.updateDisplayCollections() }
    }
    
    private func updateDisplayCollections() {
        self.notes = Array(liveNotes.freeze())
        self.goals = Array(liveGoals.freeze())
    }
    
    // MARK: - Note Actions
    func saveNote(id: ObjectId?, text: String) {
        storageManager.saveQuickNote(id: id, text: text)
    }
    
    func deleteNote(at offsets: IndexSet) {
        let idsToDelete = offsets.map { notes[$0]._id }
        idsToDelete.forEach { storageManager.deleteQuickNote(withId: $0) }
    }
    
    // MARK: - Goal Actions
    func saveGoal(id: ObjectId?, text: String) {
        storageManager.saveMiniGoal(id: id, text: text)
    }
    
    func toggleGoal(_ goal: MiniGoal) {
        storageManager.toggleMiniGoal(withId: goal._id)
    }
    
    func deleteGoal(at offsets: IndexSet) {
        let idsToDelete = offsets.map { goals[$0]._id }
        idsToDelete.forEach { storageManager.deleteMiniGoal(withId: $0) }
    }
}

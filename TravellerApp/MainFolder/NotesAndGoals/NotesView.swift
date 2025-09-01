import SwiftUI
import RealmSwift

struct NotesView: View {
    @StateObject private var viewModel = NotesViewModel()

    var body: some View {
       // NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                List {
                    Section(header: notesHeader) {
                        if viewModel.notes.isEmpty {
                            EmptySectionView(text: "You have no notes yet.")
                        } else {
                            ForEach(viewModel.notes) { note in
                                NoteCardView(note: note)
                                    .contextMenu {
                                        Button {
                                            viewModel.sheetType = .editNote(note)
                                        } label: {
                                            Label("Edit Note", systemImage: "pencil")
                                        }
                                    }
                            }
                            .onDelete(perform: viewModel.deleteNote)
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.appBackground)
                    .hideListRowSeparator()
                    
                    Section(header: goalsHeader) {
                        if viewModel.goals.isEmpty {
                            EmptySectionView(text: "You have no goals set.")
                        } else {
                            ForEach(viewModel.goals) { goal in
                                GoalCardView(goal: goal, onToggle: { viewModel.toggleGoal(goal) })
                                    .contextMenu {
                                        Button {
                                            viewModel.sheetType = .editGoal(goal)
                                        } label: {
                                            Label("Edit Goal", systemImage: "pencil")
                                        }
                                    }
                            }
                            .onDelete(perform: viewModel.deleteGoal)
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.appBackground)
                    .hideListRowSeparator()
                }
                .hideListBackground()
                .listStyle(.grouped)
            }
            .navigationTitle("Notes & Goals")
            .sheet(item: $viewModel.sheetType) { sheetType in
                NoteGoalInputSheetView(viewModel: viewModel, sheetType: sheetType)
            }
      //  }
    }
    
    private var notesHeader: some View {
        HStack {
            Text("Quick Notes").font(.title2).fontWeight(.bold)
            Spacer()
            Button { viewModel.sheetType = .newNote } label: { Image(systemName: "plus") }
        }
        .foregroundColor(.primaryText)
        .textCase(nil)
    }
    
    private var goalsHeader: some View {
        HStack {
            Text("Mini Goals").font(.title2).fontWeight(.bold)
            Spacer()
            Button { viewModel.sheetType = .newGoal } label: { Image(systemName: "plus") }
        }
        .foregroundColor(.primaryText)
        .textCase(nil)
    }
}


struct NoteCardView: View {
    let note: QuickNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(note.text)
                .foregroundColor(.primaryText)
                .lineLimit(5)
            
            Text(note.createdAt, style: .date)
                .font(.caption)
                .foregroundColor(.primaryText.opacity(0.7))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct GoalCardView: View {
    let goal: MiniGoal
    var onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 15) {
            Button(action: onToggle) {
                Image(systemName: goal.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(.accent)
            }
            .buttonStyle(.plain) 
            
            VStack(alignment: .leading, spacing: 4) {
                Text(goal.text)
                    .foregroundColor(goal.isCompleted ? .primaryText.opacity(0.6) : .primaryText)
                    .strikethrough(goal.isCompleted, color: .primaryText.opacity(0.6))
                
                Text(goal.createdAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.primaryText.opacity(0.7))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct EmptySectionView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .foregroundColor(.primaryText.opacity(0.6))
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .center)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
    }
}

// MARK: - Input Sheet View
struct NoteGoalInputSheetView: View {
    @ObservedObject var viewModel: NotesViewModel
    let sheetType: SheetType
    
    @Environment(\.presentationMode) var presentationMode
    @State private var inputText: String = ""
    
    private var navigationTitle: String {
        switch sheetType {
        case .newNote: return "New Note"
        case .editNote: return "Edit Note"
        case .newGoal: return "New Goal"
        case .editGoal: return "Edit Goal"
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack {
                    TextEditor(text: $inputText)
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                        .foregroundColor(.primaryText)
                }
                .padding()
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.accent)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save", action: save).disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                        .foregroundColor(inputText.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : .accent)
                }
            }
            .onAppear(perform: setupInitialText)
        }
    }
    
    private func setupInitialText() {
        switch sheetType {
        case .editNote(let note):
            inputText = note.text
        case .editGoal(let goal):
            inputText = goal.text
        default:
            break
        }
    }
    
    private func save() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        switch sheetType {
        case .newNote:
            viewModel.saveNote(id: nil, text: text)
        case .editNote(let note):
            viewModel.saveNote(id: note._id, text: text)
        case .newGoal:
            viewModel.saveGoal(id: nil, text: text)
        case .editGoal(let goal):
            viewModel.saveGoal(id: goal._id, text: text)
        }
        
        presentationMode.wrappedValue.dismiss()
    }
}

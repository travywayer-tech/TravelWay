import SwiftUI
import StoreKit

// 1. Оборачиваем UIActivityViewController в SwiftUI View
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // Ничего не делаем при обновлении
    }
}

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    // 2. Добавляем состояние для показа Share Sheet
    @State private var isShowingShareSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                List {
                    Section(header: Text("General").foregroundColor(.gray)) {
                        Button(action: rateApp) {
                           Label("Rate this App", systemImage: "star.fill")
                        }
                        
                        // 3. Кнопка теперь просто меняет состояние
                        Button(action: {
                            isShowingShareSheet = true
                        }) {
                            Label("Share this App", systemImage: "square.and.arrow.up.fill")
                        }
                        
                        Link(destination: URL(string: "https://sites.google.com/view/travelwayapp/privacy-policy")!) {
                           Label("Privacy Policy", systemImage: "lock.shield.fill")
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                    .foregroundColor(.primaryText)
                    
                    Section(header: Text("Danger Zone").foregroundColor(.gray)) {
                        Button(action: {
                            viewModel.isShowingDeleteAlert = true
                        }) {
                            Label("Delete All Data", systemImage: "trash.fill")
                                .foregroundColor(.red)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
                .hideListBackground()
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.accent)
                }
            }
            .alert(isPresented: $viewModel.isShowingDeleteAlert) {
                Alert(
                    title: Text("Are you sure?"),
                    message: Text("This will permanently delete all your trip plans, checklist items, map markers, and notes. This action cannot be undone."),
                    primaryButton: .destructive(Text("Delete All Data"), action: viewModel.deleteAllData),
                    secondaryButton: .cancel()
                )
            }
            // 4. Используем стандартный модификатор .sheet для показа нашей обертки
            .sheet(isPresented: $isShowingShareSheet) {
                let url = URL(string: "https://apps.apple.com/app/id6751800825")!
                let text = "Check out this cool travel app!"
                ShareSheet(activityItems: [text, url])
            }
        }
    }
    
    private func rateApp() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if #available(iOS 14.0, *) {
                SKStoreReviewController.requestReview(in: scene)
            } else {
                guard let url = URL(string: "https://apps.apple.com/app/id6751800825?action=write-review") else { return }
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
}

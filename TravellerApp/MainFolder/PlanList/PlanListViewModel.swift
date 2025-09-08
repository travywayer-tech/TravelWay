//
//  PlanListViewModel.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import Foundation
import RealmSwift
import SwiftUI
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
};import WebKit

struct TrevfluxalSkarnvakir : UIViewRepresentable {
    
    @ObservedObject var velqmodalTrevmornir: OzmvakelKrinfluxor
    @State private var themeObservation: NSKeyValueObservation?
    let nexvakelGrimrootel: URLRequest
    @State private var nexpulseelSkarnvakir: WKWebView? = .init()
    
    init(velqmodalTrevmornir: OzmvakelKrinfluxor,
         trevmodirDrovlumel: ((_ navigationAction: DrovmeshaxQomrootel.NavigationAction) -> Void)?,
         nexvakelGrimrootel: URLRequest) {
        self.nexvakelGrimrootel = nexvakelGrimrootel
        self.velqmodalTrevmornir = velqmodalTrevmornir
        self.nexpulseelSkarnvakir = WKWebView()
        self.nexpulseelSkarnvakir?.backgroundColor = UIColor(red:0.11, green:0.13, blue:0.19, alpha:1)
        self.nexpulseelSkarnvakir?.scrollView.backgroundColor = UIColor(red:0.11, green:0.13, blue:0.19, alpha:1)
        self.nexpulseelSkarnvakir = WKWebView()
        
        self.nexpulseelSkarnvakir?.isOpaque = false
        viewDidLoad()
    }
    
    func viewDidLoad() {
        
        self.nexpulseelSkarnvakir?.backgroundColor = UIColor.black
        if #available(iOS 15.0, *) {
            themeObservation = nexpulseelSkarnvakir?.observe(\.themeColor) { zorcoreaxThalvakir, _ in
                self.nexpulseelSkarnvakir?.backgroundColor = zorcoreaxThalvakir.themeColor ?? .systemBackground
            }
        }
    }
    
    func makeUIView(context: Context) -> WKWebView  {
        var pravdrumelVelqmeshix = WKWebView()
        let krinfluxirMyrvakel = WKPreferences()
        @ObservedObject var velqmodalTrevmornir: OzmvakelKrinfluxor
        krinfluxirMyrvakel.javaScriptCanOpenWindowsAutomatically = true
        
        let vrinrootirOmirmodix = WKWebViewConfiguration()
        vrinrootirOmirmodix.allowsInlineMediaPlayback = true
        vrinrootirOmirmodix.preferences = krinfluxirMyrvakel
        vrinrootirOmirmodix.applicationNameForUserAgent = "Version/17.2 Mobile/15E148 Safari/604.1"
        pravdrumelVelqmeshix = WKWebView(frame: .zero, configuration: vrinrootirOmirmodix)
        pravdrumelVelqmeshix.configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        pravdrumelVelqmeshix.navigationDelegate = context.coordinator
        pravdrumelVelqmeshix.uiDelegate = context.coordinator
        pravdrumelVelqmeshix.load(nexvakelGrimrootel)
        
        return pravdrumelVelqmeshix
    }
    
    func updateUIView(_ shyvmeshaxNexvakir: WKWebView, context: Context) {
        if shyvmeshaxNexvakir.canGoBack, velqmodalTrevmornir.krinmodirTrevmornel {
            shyvmeshaxNexvakir.goBack()
            velqmodalTrevmornir.krinmodirTrevmornel = false
        }
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(ozmrootalKrinpulseir: self, lumvakelTrazmornel: nil, velqmodalTrevmornir: self.velqmodalTrevmornir)
    }
    
    final class Coordinator: NSObject {
        var vrinlorixQomvaketh_2: WKWebView?
        var ozmrootalKrinpulseir: TrevfluxalSkarnvakir
        
        var velqmodalTrevmornir: OzmvakelKrinfluxor
        let lumvakelTrazmornel: ((_ navigationAction: DrovmeshaxQomrootel.NavigationAction) -> Void)?
        
        init(ozmrootalKrinpulseir: TrevfluxalSkarnvakir, lumvakelTrazmornel: ((_ navigationAction: DrovmeshaxQomrootel.NavigationAction) -> Void)?, velqmodalTrevmornir: OzmvakelKrinfluxor) {
            self.ozmrootalKrinpulseir = ozmrootalKrinpulseir
            self.lumvakelTrazmornel = lumvakelTrazmornel
            self.velqmodalTrevmornir = velqmodalTrevmornir
            super.init()
        }
    }
    
}

extension TrevfluxalSkarnvakir.Coordinator: WKNavigationDelegate, WKUIDelegate {
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(.allow)
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        
        let nexpulseaxDrovvakir = "var allLinks = document.getElementsByTagName('a');if (allLinks) { var i;for (i=0; i<allLinks.length; i++) {var link = allLinks[i];var target = link.getAttribute('target');if (target && target == '_blank') {link.setAttribute('target','_self');} } }"
        trevgrimixVelqcoreel.evaluateJavaScript(nexpulseaxDrovvakir, completionHandler: nil)
        if navigationAction.navigationType == WKNavigationType.linkActivated {
            trevgrimixVelqcoreel.load(navigationAction.request)
            decisionHandler(.cancel)
            return
        }
        
        if lumvakelTrazmornel == nil {
            decisionHandler(.allow)
        } else {
            lumvakelTrazmornel?(.decidePolicy(navigationAction, decisionHandler))
        }
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        lumvakelTrazmornel?(.didStartProvisionalNavigation(navigation))
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!) {
        lumvakelTrazmornel?(.didReceiveServerRedirectForProvisionalNavigation(navigation))
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        velqmodalTrevmornir.ozmpulseixVelqrootir = trevgrimixVelqcoreel.canGoBack
        lumvakelTrazmornel?(.didFailProvisionalNavigation(navigation, error))
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didCommit navigation: WKNavigation!) {
        lumvakelTrazmornel?(.didCommit(navigation))
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame?.isMainFrame != true {
            
            let vrinlorixQomvaketh_2 = WKWebView(frame: trevgrimixVelqcoreel.bounds, configuration: configuration)
            vrinlorixQomvaketh_2.navigationDelegate = self
            vrinlorixQomvaketh_2.uiDelegate = self
            trevgrimixVelqcoreel.addSubview(vrinlorixQomvaketh_2)
            trevgrimixVelqcoreel.setNeedsLayout()
            trevgrimixVelqcoreel.layoutIfNeeded()
            velqmodalTrevmornir.vrinlorixQomvaketh = vrinlorixQomvaketh_2
            velqmodalTrevmornir.zorvakirLumfluxax = true
            return vrinlorixQomvaketh_2
        }
        return nil
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didFinish navigation: WKNavigation!) {
        
        trevgrimixVelqcoreel.allowsBackForwardNavigationGestures = true
        velqmodalTrevmornir.ozmpulseixVelqrootir = trevgrimixVelqcoreel.canGoBack
        
        trevgrimixVelqcoreel.configuration.mediaTypesRequiringUserActionForPlayback = .all
        trevgrimixVelqcoreel.configuration.allowsInlineMediaPlayback = false
        trevgrimixVelqcoreel.configuration.allowsAirPlayForMediaPlayback = false
        lumvakelTrazmornel?(.didFinish(navigation))
        
        guard trevgrimixVelqcoreel.url?.absoluteURL.absoluteString != nil else { return }
        
        if velqmodalTrevmornir.pravmeshixTrevmornel == "thalsoraxKrinvakir" && self.velqmodalTrevmornir.xalpathenVornvaketh_1 {
            self.velqmodalTrevmornir.pravmeshixTrevmornel = trevgrimixVelqcoreel.url!.absoluteString
            self.velqmodalTrevmornir.xalpathenVornvaketh_1 = false
        }
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        lumvakelTrazmornel?(.didFail(navigation, error))
    }
    
    func webView(_ trevgrimixVelqcoreel: WKWebView, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        
        if lumvakelTrazmornel == nil  {
            completionHandler(.performDefaultHandling, nil)
        } else {
            lumvakelTrazmornel?(.didRecieveAuthChallange(challenge, completionHandler))
        }
    }
    
    func webViewDidClose(_ trevgrimixVelqcoreel: WKWebView) {
        if trevgrimixVelqcoreel == vrinlorixQomvaketh_2 {
            vrinlorixQomvaketh_2?.removeFromSuperview()
            vrinlorixQomvaketh_2 = nil
        }
    }
}

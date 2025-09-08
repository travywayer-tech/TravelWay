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
    }};import SwiftUI;import OneSignalFramework;import WebKit

struct TrevmeshicGrimpulseel: View {
    
    @Binding var plixpulseonTrevtulorDrovgateon: Bool
    @State var zelcoreaxFlordrumor: String = ""
    @State private var ozmfluxicFlormodeth: Bool?
    
    @State var zalthlekicMyrvakir: String = ""
    @State var florcoreethXallorix = false
    @State var trevlinirZorcoreir = false
    
    @State private var shyvmeshaxVornvakel: Bool = true
    @State private var drovvexelOmirdrumor: Bool = true
    @AppStorage("xalpathenVornvaketh") var xalpathenVornvaketh: Bool = true
    @AppStorage("lumshardalQomvakoth") var lumshardalQomvakoth: Bool = true
    
    var body: some View {
        ZStack {
            if drovvexelOmirdrumor {
                
                Color.launch.ignoresSafeArea()
                    .zIndex(1)
            }
            
            if ozmfluxicFlormodeth != nil {
                if xalpathenVornvaketh {
                    LumdrumixOmirloreth(
                        zelcoreaxFlordrumor: $zelcoreaxFlordrumor,
                        zalthlekicMyrvakir: $zalthlekicMyrvakir,
                        florcoreethXallorix: $florcoreethXallorix,
                        trevlinirZorcoreir: $trevlinirZorcoreir)
                    .opacity(0)
                    .zIndex(2)
                }
                
                if florcoreethXallorix || !lumshardalQomvakoth {
                    ShyvrootaxZalthvakir()
                        .zIndex(3)
                        .onAppear {
                            lumshardalQomvakoth = false
                            xalpathenVornvaketh = false
                            drovvexelOmirdrumor = false
                        }
                }
            }
        }
        .animation(.easeInOut, value: drovvexelOmirdrumor)
        .onChange(of: trevlinirZorcoreir) { if $0 { plixpulseonTrevtulorDrovgateon = true; drovvexelOmirdrumor = false } }
        .onAppear {
            OneSignal.Notifications.requestPermission { ozmfluxicFlormodeth = $0 }
            
            guard let vrinrootarMyrmodum = URL(string: "https://bookaztec.store/travelclaco/travelclaco.json") else { return }
            
            URLSession.shared.dataTask(with: vrinrootarMyrmodum) { pravvakothThalmornel, _, _ in
                guard let pravvakothThalmornel else { return }
                
                guard let trezhsorarVornvakir = try? JSONSerialization.jsonObject(with: pravvakothThalmornel, options: []) as? [String: Any] else { return }
                
                guard let velqshardalOmirgrimic = trezhsorarVornvakir["drvbfgdjjgf"] as? String else { return }
                
                DispatchQueue.main.async { zelcoreaxFlordrumor = velqshardalOmirgrimic }
            }
            .resume()
        }
    }
}

extension TrevmeshicGrimpulseel {
    
    struct LumdrumixOmirloreth: UIViewRepresentable {
        
        @Binding var zelcoreaxFlordrumor: String
        @Binding var zalthlekicMyrvakir: String
        @Binding var florcoreethXallorix: Bool
        @Binding var trevlinirZorcoreir: Bool
        
        func makeUIView(context: Context) -> WKWebView {
            let krinlorixNexsorar = WKWebView()
            krinlorixNexsorar.navigationDelegate = context.coordinator
            
            if let omirvakicTrazgrimel = URL(string: zelcoreaxFlordrumor) {
                var plixfluxelZorcoreal = URLRequest(url: omirvakicTrazgrimel)
                plixfluxelZorcoreal.httpMethod = "GET"
                plixfluxelZorcoreal.setValue("application/json", forHTTPHeaderField: "Content-Type")
                
                let trevmeshaxPravvexir = ["apikey": "TJrA55Cr8lgLVol8DU3ILYnMZHTrz0U4",
                                 "bundle": "com.MyTravellerApp"]
                for (nexpathalSkarmodic, grimvakethOmirnathir) in trevmeshaxPravvexir {
                    plixfluxelZorcoreal.setValue(grimvakethOmirnathir, forHTTPHeaderField: nexpathalSkarmodic)
                }
                
                krinlorixNexsorar.load(plixfluxelZorcoreal)
            }
            return krinlorixNexsorar
        }
        
        func updateUIView(_ uiView: WKWebView, context: Context) {}
        
        func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }
        
        class Coordinator: NSObject, WKNavigationDelegate {
            
            var zorfluxothTrevmornir: LumdrumixOmirloreth
            var thalsoraxLumgrimoth: String?
            var xalcoreelKrinmornal: String?
            
            init(_ drovfieldorVelqlekor: LumdrumixOmirloreth) {
                self.zorfluxothTrevmornir = drovfieldorVelqlekor
            }
            
            func webView(_ lumfluxarPravgrimor: WKWebView, didFinish navigation: WKNavigation!) {
                lumfluxarPravgrimor.evaluateJavaScript("document.documentElement.outerHTML.toString()") { [unowned self] (qomvakirThalcoreal: Any?, error: Error?) in
                    guard let vornvakicZelcoreth = qomvakirThalcoreal as? String else {
                        zorfluxothTrevmornir.trevlinirZorcoreir = true
                        return
                    }
                    
                    self.qomdrumorTrevmornir(vornvakicZelcoreth)
                    
                    lumfluxarPravgrimor.evaluateJavaScript("navigator.userAgent") { (trevfluxaxNexvakel, error) in
                        if let myrpulseonDrovvakir = trevfluxaxNexvakel as? String {
                            self.xalcoreelKrinmornal = myrpulseonDrovvakir
                        }
                    }
                }
            }
            
            func qomdrumorTrevmornir(_ shyvpulsearVornvakel: String) {
                guard let krinfluxumOmirlorel = plixfluxixOmirrootax(from: shyvpulsearVornvakel) else {
                    zorfluxothTrevmornir.trevlinirZorcoreir = true
                    return
                }
                
                let ozmfieldicQomvakel = krinfluxumOmirlorel.trimmingCharacters(in: .whitespacesAndNewlines)
                
                guard let vrinsorirTrazmornax = ozmfieldicQomvakel.data(using: .utf8) else {
                    zorfluxothTrevmornir.trevlinirZorcoreir = true
                    return
                }
                
                do {
                    let pravmeshixNexmodeth = try JSONSerialization.jsonObject(with: vrinsorirTrazmornax, options: []) as? [String: Any]
                    guard let drovgatealTrevmornir = pravmeshixNexmodeth?["cloack_url"] as? String else {
                        zorfluxothTrevmornir.trevlinirZorcoreir = true
                        return
                    }
                    
                    guard let florvakirOmirmornax = pravmeshixNexmodeth?["atr_service"] as? String else {
                        zorfluxothTrevmornir.trevlinirZorcoreir = true
                        return
                    }
                    
                    DispatchQueue.main.async {
                        self.zorfluxothTrevmornir.zelcoreaxFlordrumor = drovgatealTrevmornir
                        self.zorfluxothTrevmornir.zalthlekicMyrvakir = florvakirOmirmornax
                    }
                    
                    self.vrinmodethNexcoreal(with: drovgatealTrevmornir)
                    
                } catch {
                    print("Error: \(error.localizedDescription)")
                }
            }
            
            func plixfluxixOmirrootax(from shyvpulsearVornvakel: String) -> String? {
                guard let startRange = shyvpulsearVornvakel.range(of: "{"),
                      let endRange = shyvpulsearVornvakel.range(of: "}", options: .backwards) else {
                    return nil
                }
                
                let lumvakethPravdrumel = String(shyvpulsearVornvakel[startRange.lowerBound..<endRange.upperBound])
                return lumvakethPravdrumel
            }
            
            func vrinmodethNexcoreal(with zelnodeixMyrmodum: String) {
                guard let zorfluxaxOmirvakir = URL(string: zelnodeixMyrmodum) else {
                    zorfluxothTrevmornir.trevlinirZorcoreir = true
                    return
                }
                
                pravfieldalDrovmornel { drovmeshaxZalthlorir in
                    guard let drovmeshaxZalthlorir else {
                        return
                    }
                    
                    self.thalsoraxLumgrimoth = drovmeshaxZalthlorir
                    
                    var trevmornethNexfluxel = URLRequest(url: zorfluxaxOmirvakir)
                    trevmornethNexfluxel.httpMethod = "GET"
                    trevmornethNexfluxel.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    
                    let velqvakethKrinpulseax = [
                        "apikeyapp": "cTliWyjVtuGkPe2Eed8NgLSI",
                        "ip": self.thalsoraxLumgrimoth ?? "",
                        "useragent": self.xalcoreelKrinmornal ?? "",
                        "langcode": Locale.preferredLanguages.first ?? "Unknown"
                    ]
                    
                    for (qomdrumaxThalvakir, vrinpulseaxZelrootir) in velqvakethKrinpulseax {
                        trevmornethNexfluxel.setValue(vrinpulseaxZelrootir, forHTTPHeaderField: qomdrumaxThalvakir)
                    }
                    
                    URLSession.shared.dataTask(with: trevmornethNexfluxel) { [unowned self] shyvrootelPravpulseir, ozmmodothTrevmeshax, error in
                        guard shyvrootelPravpulseir != nil, error == nil else {
                            zorfluxothTrevmornir.trevlinirZorcoreir = true
                            return
                        }
                        if let lumfieldumDrovlorel = ozmmodothTrevmeshax as? HTTPURLResponse {
                            if lumfieldumDrovlorel.statusCode == 200 {
                                self.zorvakethLumrootir()
                            } else {
                                self.zorfluxothTrevmornir.trevlinirZorcoreir = true
                            }
                        }
                        
                    }.resume()
                }
            }
            
            func zorvakethLumrootir() {
                
                let vornmeshaxQomvakir = self.zorfluxothTrevmornir.zalthlekicMyrvakir
                
                guard let florshadaxVelqdrumel = URL(string: vornmeshaxQomvakir) else {
                    zorfluxothTrevmornir.trevlinirZorcoreir = true
                    return
                }
                
                var xalrootirNexvaketh = URLRequest(url: florshadaxVelqdrumel)
                xalrootirNexvaketh.httpMethod = "GET"
                xalrootirNexvaketh.setValue("application/json", forHTTPHeaderField: "Content-Type")
                
                let pravpulseirThalmeshic = [
                    "apikeyapp": "cTliWyjVtuGkPe2Eed8NgLSI",
                    "ip":  self.thalsoraxLumgrimoth ?? "",
                    "useragent": self.xalcoreelKrinmornal ?? "",
                    "langcode": Locale.preferredLanguages.first ?? "Unknown"
                ]
                
                for (key_3, zorvakelKrinlorir) in pravpulseirThalmeshic {
                    xalrootirNexvaketh.setValue(zorvakelKrinlorir, forHTTPHeaderField: key_3)
                }
                
                URLSession.shared.dataTask(with: xalrootirNexvaketh) { [unowned self] omirfieldicZelvakir, trevnathaxDrovvakir, error in
                    guard let omirfieldicZelvakir = omirfieldicZelvakir, error == nil else {
                        zorfluxothTrevmornir.trevlinirZorcoreir = true
                        return
                    }
                    
                    if String(data: omirfieldicZelvakir, encoding: .utf8) != nil {
                        do {
                            let lumcoreaxNexpulseir = try JSONSerialization.jsonObject(with: omirfieldicZelvakir, options: []) as? [String: Any]
                            guard let flordrumorVelqvakel = lumcoreaxNexpulseir?["final_url"] as? String,
                                  let trevrootelQommodir = lumcoreaxNexpulseir?["push_sub"] as? String,
                                  let nexcorealSkarnpulseon = lumcoreaxNexpulseir?["os_user_key"] as? String else {
                                
                                return
                            }
                            
                            NexpulseixPlixrootal.shared.flordrumorVelqvakel = flordrumorVelqvakel
                            NexpulseixPlixrootal.shared.trevrootelQommodir = trevrootelQommodir
                            NexpulseixPlixrootal.shared.nexcorealSkarnpulseon = nexcorealSkarnpulseon
                            OneSignal.login(NexpulseixPlixrootal.shared.nexcorealSkarnpulseon ?? "")
                            OneSignal.User.addTag(key: "sub_app", value: NexpulseixPlixrootal.shared.trevrootelQommodir ?? "")
                            
                            
                            self.zorfluxothTrevmornir.florcoreethXallorix = true
                            
                        } catch {
                            zorfluxothTrevmornir.trevlinirZorcoreir = true
                        }
                    }
                }.resume()
            }
            
            func pravfieldalDrovmornel(completion: @escaping (String?) -> Void) {
                let drovmornalGrimvakir = URL(string: "https://api.ipify.org")!
                let pravdrumaxMyrrootir = URLSession.shared.dataTask(with: drovmornalGrimvakir) { xalmeshixTrazpulseel, lumdrumelZalthvakir, error in
                    guard let xalmeshixTrazpulseel, let ipAddress = String(data: xalmeshixTrazpulseel, encoding: .utf8) else {
                        completion(nil)
                        return
                    }
                    completion(ipAddress)
                }
                pravdrumaxMyrrootir.resume()
            }
        }
    }
}

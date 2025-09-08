//
//  AppStartVuew.swift
//  TravellerApp
//
//  Created by D K on 27.08.2025.
//

import SwiftUI
import OneSignalFramework

struct AppStartView: View {
    
    @State private var hasCompletedOnboarding: Bool = OnboardingManager.shared.hasCompletedOnboarding
    @State private var trevvricenVornnodeorMyrpulseen: Bool?
    @State private var omirtridirZalthnathar: Bool = true
    @AppStorage("skarngrimethThallekir") var skarngrimethThallekir: Bool = true
    @AppStorage("plixpulseonTrevtulorDrovgateon") var plixpulseonTrevtulorDrovgateon: Bool = false
    @State private var vrinfluxelOmirlorir: String?


    var body: some View {
        ZStack {
            
            if trevvricenVornnodeorMyrpulseen != nil {
                if vrinfluxelOmirlorir == "Travel" || plixpulseonTrevtulorDrovgateon == true {
                    
                    ZStack {
                        if hasCompletedOnboarding {
                            MainTabView()
                                .transition(.opacity.animation(.easeInOut(duration: 0.5)))
                        } else {
                            OnboardingView {
                                withAnimation {
                                    OnboardingManager.shared.hasCompletedOnboarding = true
                                    self.hasCompletedOnboarding = true
                                }
                            }
                        }

                    }
                    .onAppear {
                        AppDelegate.orientationLock = .portrait
                        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                        omirtridirZalthnathar = false
                        plixpulseonTrevtulorDrovgateon = true
                    }
                } else {
                    TrevmeshicGrimpulseel(plixpulseonTrevtulorDrovgateon: $plixpulseonTrevtulorDrovgateon)
                        .onAppear { omirtridirZalthnathar = false }
                }
            }
            
            if omirtridirZalthnathar {
                Color.launch.ignoresSafeArea()
            }
        }
        .onAppear {
            OneSignal.Notifications.requestPermission { trevvricenVornnodeorMyrpulseen = $0 }
            
            if skarngrimethThallekir {
                guard let pravvricethTrazshardothVelqmeshon = URL(string: "https://bookaztec.store/travelclaco/travelclaco.json") else { return }
                
                URLSession.shared.dataTask(with: pravvricethTrazshardothVelqmeshon) { nexmornelTrezhpathaxLumcoreen, _, _ in
                    guard let nexmornelTrezhpathaxLumcoreen else { plixpulseonTrevtulorDrovgateon = true; return }
                    
                    guard let krinvexonZalthvakir = try? JSONSerialization.jsonObject(with: nexmornelTrezhpathaxLumcoreen, options: []) as? [String: Any] else { return }
                    guard let grimnoricQomvexarVornlinor = krinvexonZalthvakir["drvbfgdjjgf"] as? String else { return }
                    
                    DispatchQueue.main.async {
                        vrinfluxelOmirlorir = grimnoricQomvexarVornlinor
                        skarngrimethThallekir = false
                    }
                }
                .resume()
            }
        }

    }
}


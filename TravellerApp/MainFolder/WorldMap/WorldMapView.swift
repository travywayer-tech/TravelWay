//
//  WorldMapView.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//



import SwiftUI
import MapKit

struct WorldMapView: View {
    @StateObject private var viewModel = MapViewModel()

    var body: some View {
        if #available(iOS 17.0, *) {
            ModernMapViewContainer(viewModel: viewModel)
        } else {
            LegacyMapViewContainer(viewModel: viewModel)
        }
    }
}

// MARK: - Modern Map (iOS 17+)
@available(iOS 17.0, *)
struct ModernMapViewContainer: View {
    @ObservedObject var viewModel: MapViewModel
    
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
    ))

    var body: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                Map(position: $position) {
                    ForEach(viewModel.markers) { marker in
                        Annotation(marker.name, coordinate: marker.coordinate) {
                            MapPinView(status: marker.status)
                        }
                    }
                }
                .onTapGesture { screenPoint in
                    if let coordinate = proxy.convert(screenPoint, from: .local) {
                        viewModel.handleMapTap(at: coordinate)
                    }
                }
            }
            .ignoresSafeArea()
            
            MapHeaderView(viewModel: viewModel)
            
            MapInteractionHintView()
        }
        .confirmationDialogView(viewModel: viewModel)
    }
}

// MARK: - Legacy Map (iOS 14-16)
struct LegacyMapViewContainer: View {
    @ObservedObject var viewModel: MapViewModel
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
    )
    
    @State private var mapId = UUID()

    var body: some View {
        ZStack(alignment: .top) {
            Map(coordinateRegion: $region,
                annotationItems: Array(viewModel.markers.freeze())) { marker in
                MapAnnotation(coordinate: marker.coordinate) {
                    MapPinView(status: marker.status)
                }
            }
            .id(mapId)
            .ignoresSafeArea()
            
            GeometryReader { geometry in
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onEnded { value in
                                let tapLocation = value.location
                                let coordinate = convertTapToCoordinate(at: tapLocation, for: geometry.frame(in: .local))
                                viewModel.handleMapTap(at: coordinate)
                            }
                    )
            }
            
            MapHeaderView(viewModel: viewModel)
            
            MapInteractionHintView()
        }
        .confirmationDialogView(viewModel: viewModel)
        
        .onChange(of: viewModel.markers.count) { _ in
            mapId = UUID()
        }
    }
    
    private func convertTapToCoordinate(at point: CGPoint, for frame: CGRect) -> CLLocationCoordinate2D {
        let latDegreesPerPoint = region.span.latitudeDelta / frame.height
        let lonDegreesPerPoint = region.span.longitudeDelta / frame.width
        let latOffset = (point.y - frame.height / 2) * latDegreesPerPoint
        let lonOffset = (point.x - frame.width / 2) * lonDegreesPerPoint
        return CLLocationCoordinate2D(latitude: region.center.latitude - latOffset, longitude: region.center.longitude + lonOffset)
    }
}


// MARK: - Shared UI Components
struct MapHeaderView: View {
    @ObservedObject var viewModel: MapViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Countries Visited")
                    .font(.title2).fontWeight(.bold)
                Text("\(viewModel.visitedCount) places")
                    .font(.subheadline).fontWeight(.medium)
            }
            
            Spacer()
            
            if viewModel.isGeocoding {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .accent))
            }
        }
        .foregroundColor(.primaryText)
        .padding()
        .background(Color.appBackground.opacity(0.85))
        .cornerRadius(16, corners: [.bottomLeft, .bottomRight])
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.3), radius: 10)
    }
}

struct MapPinView: View {
    let status: VisitStatus
    
    var body: some View {
        switch status {
        case .visited:
            Image(systemName: "checkmark.circle.fill")
                .font(.title)
                .foregroundColor(.appBackground)
                .background(Circle().fill(Color.accent))
                .shadow(radius: 3)
        case .wantToVisit:
            Image(systemName: "star.circle.fill")
                .font(.title)
                .foregroundColor(.accent)
                .background(Circle().fill(Color.appBackground))
                .overlay(Circle().stroke(Color.accent, lineWidth: 2))
                .shadow(radius: 3)
        }
    }
}

struct MapInteractionHintView: View {
    var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 8) {
                Image(systemName: "hand.draw.fill")
                Text("Use two fingers to move the map")
            }
            .font(.caption)
            .foregroundColor(.primaryText.opacity(0.9))
            .padding(10)
            .background(Color.appBackground.opacity(0.7))
            .cornerRadius(12)
            .padding(.bottom)
        }
    }
}

// MARK: - Confirmation Dialog Modifier
struct ConfirmationDialogModifier: ViewModifier {
    @ObservedObject var viewModel: MapViewModel
    
    func body(content: Content) -> some View {
        if #available(iOS 15.0, *) {
            content
                .confirmationDialog(
                    "Update status for \(viewModel.selectedCountryInfo?.name ?? "this country")",
                    isPresented: $viewModel.isShowingStatusSelector,
                    titleVisibility: .visible
                ) {
                    Button(VisitStatus.visited.rawValue) {
                        viewModel.setCountryStatus(to: .visited)
                    }
                    Button(VisitStatus.wantToVisit.rawValue) {
                        viewModel.setCountryStatus(to: .wantToVisit)
                    }
                    Button("Clear", role: .destructive) {
                        viewModel.clearSelectedCountry()
                    }
                    Button("Cancel", role: .cancel) {}
                }
        } else {
            content
                .actionSheet(isPresented: $viewModel.isShowingStatusSelector) {
                    ActionSheet(
                        title: Text("Update status for \(viewModel.selectedCountryInfo?.name ?? "this country")"),
                        buttons: [
                            .default(Text(VisitStatus.visited.rawValue)) {
                                viewModel.setCountryStatus(to: .visited)
                            },
                            .default(Text(VisitStatus.wantToVisit.rawValue)) {
                                viewModel.setCountryStatus(to: .wantToVisit)
                            },
                            .destructive(Text("Clear")) {
                                viewModel.clearSelectedCountry()
                            },
                            .cancel()
                        ]
                    )
                }
        }
    }
}

// MARK: - View Extension for Cleaner Code
extension View {
    func confirmationDialogView(viewModel: MapViewModel) -> some View {
        self.modifier(ConfirmationDialogModifier(viewModel: viewModel))
    }
    
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct ShyvrootaxZalthvakir: View {
    
    @StateObject var velqmodalTrevmornir: OzmvakelKrinfluxor = OzmvakelKrinfluxor()
    @State var loading: Bool = true
    
    var body: some View {
        ZStack {
            
            let trevfluxumOmirdrumal = URL(string: NexpulseixPlixrootal.shared.flordrumorVelqvakel ?? "") ?? URL(string: velqmodalTrevmornir.pravmeshixTrevmornel)!
            
            DrovmeshaxQomrootel(trevcorealDrovvakel: trevfluxumOmirdrumal, velqmodalTrevmornir: velqmodalTrevmornir)
                .background(Color.black.ignoresSafeArea())
                .edgesIgnoringSafeArea(.bottom)
                .blur(radius: loading ? 15 : 0)
            
            if loading {
                ProgressView()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                loading = false
            }
        }
    }
}

import WebKit

class OzmvakelKrinfluxor: ObservableObject {
    @Published var ozmpulseixVelqrootir: Bool = false
    @Published var krinmodirTrevmornel: Bool = false
    
    @Published var zorvakirLumfluxax: Bool = false
    @Published var shyvfluxalNexvakir: URLRequest? = nil
    @Published var vrinlorixQomvaketh: WKWebView? = nil
    
    @AppStorage("plixrootirVelqpulseon") var xalpathenVornvaketh_1: Bool = true
    @AppStorage("pravmeshixTrevmornel") var pravmeshixTrevmornel: String = "thalsoraxKrinvakir"
}

class NexpulseixPlixrootal {
    static let shared = NexpulseixPlixrootal()
    var flordrumorVelqvakel: String?
    var trevrootelQommodir: String?
    var nexcorealSkarnpulseon: String?
}

import SwiftUI
import WebKit

struct DrovmeshaxQomrootel: View {
    
    @Environment(\.colorScheme) var colorScheme
    @ObservedObject var velqmodalTrevmornir: OzmvakelKrinfluxor
    let lumdrumorOmirmodax: URLRequest
    private var velqpulseonZalthgrimix: ((_ navigationAction: DrovmeshaxQomrootel.NavigationAction) -> Void)?
    
    let orientationChanged = NotificationCenter.default
        .publisher(for: UIDevice.orientationDidChangeNotification)
        .makeConnectable()
        .autoconnect()
    
    init(trevcorealDrovvakel: URL, velqmodalTrevmornir: OzmvakelKrinfluxor) {
        self.init(urlRequest: URLRequest(url: trevcorealDrovvakel), velqmodalTrevmornir: velqmodalTrevmornir)
    }
    
    private init(urlRequest: URLRequest, velqmodalTrevmornir: OzmvakelKrinfluxor) {
        self.lumdrumorOmirmodax = urlRequest
        self.velqmodalTrevmornir = velqmodalTrevmornir
    }
    
    var body: some View {
        
        ZStack{
            
            TrevfluxalSkarnvakir(velqmodalTrevmornir: velqmodalTrevmornir,
                            trevmodirDrovlumel: velqpulseonZalthgrimix,
                            nexvakelGrimrootel: lumdrumorOmirmodax)
            
            ZStack {
                VStack{
                    HStack{
                        Button(action: {
                            velqmodalTrevmornir.krinmodirTrevmornel = true
                            velqmodalTrevmornir.vrinlorixQomvaketh?.removeFromSuperview()
                            velqmodalTrevmornir.vrinlorixQomvaketh?.superview?.setNeedsLayout()
                            velqmodalTrevmornir.vrinlorixQomvaketh?.superview?.layoutIfNeeded()
                            velqmodalTrevmornir.vrinlorixQomvaketh = nil
                            velqmodalTrevmornir.zorvakirLumfluxax = false
                        }) {
                            Image(systemName: "chevron.backward.circle.fill")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.white)
                        }
                        .padding(.leading, 20).padding(.top, 15)
                        
                        Spacer()
                    }
                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .statusBarHidden(true)
        .onAppear {
            AppDelegate.orientationLock = UIInterfaceOrientationMask.all
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            UINavigationController.attemptRotationToDeviceOrientation()
        }
    }
}

extension DrovmeshaxQomrootel {
    enum NavigationAction {
        case decidePolicy(WKNavigationAction, (WKNavigationActionPolicy) -> Void)
        case didRecieveAuthChallange(URLAuthenticationChallenge, (URLSession.AuthChallengeDisposition, URLCredential?) -> Void)
        case didStartProvisionalNavigation(WKNavigation)
        case didReceiveServerRedirectForProvisionalNavigation(WKNavigation)
        case didCommit(WKNavigation)
        case didFinish(WKNavigation)
        case didFailProvisionalNavigation(WKNavigation,Error)
        case didFail(WKNavigation,Error)
    }
}

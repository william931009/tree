import SwiftUI
import MapKit

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var locationService: LocationService
    @Environment(\.openURL) private var openURL
    @State private var position: MapCameraPosition = .region(.init(center: .init(latitude: 25.0330, longitude: 121.5654), span: .init(latitudeDelta: 0.025, longitudeDelta: 0.025)))
    @State private var state: ContentState = .content
    @State private var selectedPoint: LifeTouchpoint?
    @State private var showWarmAI = false
    @State private var greenView = true
    @State private var showRoute = true
    @State private var showLocationDeniedAlert = false
    @State private var nearbyPoints: [LifeTouchpoint] = []
    @State private var isSearchingNearby = false
    private let nearbyService = NearbyPlaceService()

    private var routeCoordinates: [CLLocationCoordinate2D] {
        displayedPoints.prefix(6).map(\.coordinate)
    }

    private var displayedPoints: [LifeTouchpoint] {
        nearbyPoints.isEmpty ? MockData.touchpoints : nearbyPoints
    }

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .content: mapExperience
                case .loading: ProgressView("正在尋找附近的生活觸點…").frame(maxWidth: .infinity, maxHeight: .infinity)
                case .empty: ContentUnavailableView("附近還沒有內容", systemImage: "map", description: Text("仍可用暖語芽記錄此刻，或稍後再看看。"))
                case .offline: ContentUnavailableView("目前離線", systemImage: "wifi.slash", description: Text("已保留最近的內容，連線後會自動更新。"))
                }
            }
            .background(ShikijuTheme.background)
            .navigationTitle("生活地圖")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu { Picker("預覽狀態", selection: $state) { ForEach(ContentState.allCases) { Text($0.rawValue).tag($0) } } } label: { Image(systemName: "ellipsis.circle") }
                }
                ToolbarItem(placement: .topBarTrailing) { Button { showWarmAI = true } label: { Label("暖語芽", systemImage: "sparkles") } }
            }
            .sheet(item: $selectedPoint) { TouchpointSheet(point: $0) }
            .sheet(isPresented: $showWarmAI) { NavigationStack { WarmAIView() } }
            .onChange(of: locationService.location) { _, location in
                guard let coordinate = location?.coordinate else { return }
                withAnimation { position = .region(.init(center: coordinate, span: .init(latitudeDelta: 0.012, longitudeDelta: 0.012))) }
                Task { await loadNearbyPlaces(from: location!) }
            }
            .onChange(of: locationService.authorizationStatus) { _, _ in
                showLocationDeniedAlert = locationService.isDenied
            }
            .alert("需要定位權限", isPresented: $showLocationDeniedAlert) {
                Button("前往設定") { openURL(URL(string: UIApplication.openSettingsURLString)!) }
                Button("稍後", role: .cancel) { }
            } message: {
                Text("開啟「使用 App 期間」定位，即可在地圖顯示目前位置。拒絕後仍可手動瀏覽。")
            }
        }
    }

    private var mapExperience: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position) {
                if showRoute {
                    MapPolyline(coordinates: routeCoordinates)
                        .stroke(ShikijuTheme.primary, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round, dash: [2, 10]))
                }
                ForEach(displayedPoints) { point in
                    Annotation(point.name, coordinate: point.coordinate, anchor: .bottom) {
                        Button { selectedPoint = point } label: {
                            VStack(spacing: 3) {
                                Image(systemName: store.visitedTouchpointIDs.contains(point.id) ? "checkmark" : icon(for: point))
                                    .font(.headline).foregroundStyle(.white).frame(width: 46, height: 46)
                                    .background(store.visitedTouchpointIDs.contains(point.id) ? ShikijuTheme.secondary : ShikijuTheme.primary)
                                    .clipShape(Circle()).overlay(Circle().stroke(.white, lineWidth: 4)).shadow(radius: 5)
                                Text(point.name).font(.caption2.bold()).padding(.horizontal, 7).padding(.vertical, 4)
                                    .background(.ultraThinMaterial).clipShape(Capsule())
                            }
                        }.buttonStyle(.plain)
                    }
                }
            }
            .mapStyle(greenView ? .standard(elevation: .realistic, pointsOfInterest: .excludingAll, showsTraffic: false) : .standard)
            .mapControls { MapCompass(); MapScaleView(); MapUserLocationButton() }
            .overlay(alignment: .top) { controls.padding(.top, 12) }
            .overlay(alignment: .trailing) {
                Button { locationService.requestCurrentLocation() } label: {
                    Image(systemName: locationService.location == nil ? "location" : "location.fill")
                        .frame(width: 48, height: 48).background(.ultraThinMaterial).clipShape(Circle()).shadow(radius: 4)
                }
                .accessibilityLabel("顯示我的目前位置")
                .padding(.trailing, 14)
            }
            .overlay {
                if isSearchingNearby {
                    ProgressView("正在尋找附近任務…").padding().background(.regularMaterial).clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            routeCard.padding()
        }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Picker("地圖視角", selection: $greenView) {
                Label("綠意", systemImage: "leaf").tag(true)
                Label("街道", systemImage: "map").tag(false)
            }.pickerStyle(.segmented).frame(width: 180)
            Button { showRoute.toggle() } label: { Image(systemName: showRoute ? "point.topleft.down.to.point.bottomright.curvepath.fill" : "point.topleft.down.to.point.bottomright.curvepath").frame(width: 44, height: 32) }
                .background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 9))
        }.padding(8).background(.thinMaterial).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var routeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { Label(nearbyPoints.isEmpty ? MockData.route.name : "附近生活任務", systemImage: "figure.walk"); Spacer(); Text("\(store.visitedTouchpointIDs.count)/\(displayedPoints.count)").font(.headline).foregroundStyle(ShikijuTheme.primary) }
            Text(nearbyPoints.isEmpty ? MockData.route.summary : "依你的目前位置整理公園、車站、長照據點、圖書館與社區中心").font(.subheadline).foregroundStyle(.secondary)
            ProgressView(value: Double(store.visitedTouchpointIDs.count), total: Double(max(displayedPoints.count, 1))).tint(ShikijuTheme.primary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(displayedPoints) { point in
                        Button { selectedPoint = point } label: {
                            Label(point.name, systemImage: store.visitedTouchpointIDs.contains(point.id) ? "checkmark.circle.fill" : "circle")
                        }.buttonStyle(.bordered).tint(ShikijuTheme.primary)
                    }
                }
            }
        }.shikijuCard()
    }

    private func icon(for point: LifeTouchpoint) -> String {
        switch point.category {
        case "公園", "綠地": "leaf.fill"
        case "車站": "tram.fill"
        case "長照據點": "heart.fill"
        case "圖書館": "books.vertical.fill"
        case "社區中心", "社區": "person.3.fill"
        default: "mappin"
        }
    }

    private func loadNearbyPlaces(from location: CLLocation) async {
        isSearchingNearby = true
        let points = await nearbyService.search(around: location)
        nearbyPoints = points
        isSearchingNearby = false
    }
}

private struct TouchpointSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let point: LifeTouchpoint
    @State private var showWarmAI = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Label(point.category, systemImage: "mappin.and.ellipse").foregroundStyle(ShikijuTheme.primary)
                    Text(point.name).font(.largeTitle.bold())
                    Text(point.prompt).font(.title3)
                    Label(point.distance, systemImage: "figure.walk").foregroundStyle(.secondary)
                    if let task = point.taskTitle {
                        VStack(alignment: .leading, spacing: 6) { Text("附近生活機會").font(.caption).foregroundStyle(.secondary); Text(task).font(.headline) }.shikijuCard()
                    }
                    Button { store.toggleVisited(point.id) } label: {
                        Label(store.visitedTouchpointIDs.contains(point.id) ? "取消到訪紀錄" : "記錄我來過", systemImage: store.visitedTouchpointIDs.contains(point.id) ? "arrow.uturn.backward" : "checkmark.circle").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent).tint(ShikijuTheme.primary)
                    Button { showWarmAI = true } label: { Label("用暖語芽記下這一刻", systemImage: "sparkles").frame(maxWidth: .infinity) }.buttonStyle(.bordered)
                    Text("到訪由你主動確認，不會在背景持續追蹤或自動公開位置。").font(.footnote).foregroundStyle(.secondary)
                }.padding()
            }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .sheet(isPresented: $showWarmAI) { NavigationStack { WarmAIView(initialPrompt: point.prompt) } }
        }
        .presentationDetents([.medium, .large])
    }
}

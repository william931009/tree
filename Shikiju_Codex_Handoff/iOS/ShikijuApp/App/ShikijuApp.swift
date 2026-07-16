import SwiftUI

@main
struct ShikijuApp: App {
    @StateObject private var store = AppStore()
    @StateObject private var locationService = LocationService()
    var body: some Scene {
        WindowGroup {
            AppEntryView()
                .environmentObject(store)
                .environmentObject(locationService)
        }
    }
}

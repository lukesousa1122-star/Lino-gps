import SwiftUI
import MapKit
import SwiftData

struct RootView: View {
    @StateObject private var location = LocationService()
    @StateObject private var simulation = SimulationService()
    @StateObject private var search = PlaceSearchService()
    @StateObject private var subscription = SubscriptionService()
    @State private var tab = 0
    @Environment(\.modelContext) private var modelContext
    @AppStorage("juno.saveHistory") private var saveHistory = true
    var body: some View {
        TabView(selection: $tab) {
            MapScreen(location: location, simulation: simulation, search: search)
                .tabItem { Label("Map", systemImage: "map.fill") }.tag(0)
            ToolsScreen(simulation: simulation, location: location)
                .tabItem { Label("Tools", systemImage: "location.north.circle") }.tag(1)
            SavedScreen()
                .tabItem { Label("Saved", systemImage: "bookmark") }.tag(2)
            DevicesScreen()
                .tabItem { Label("Devices", systemImage: "cable.connector") }.tag(3)
            AssistantScreen()
                .tabItem { Label("Juno AI", systemImage: "sparkles") }.tag(4)
            SettingsScreen(location: location, subscription: subscription)
                .tabItem { Label("Settings", systemImage: "gearshape") }.tag(5)
        }.tint(.white)
        .task { await subscription.load() }
        .onChange(of: location.location?.timestamp) { _, _ in
            guard saveHistory, let fix = location.location, fix.horizontalAccuracy >= 0 else { return }
            modelContext.insert(LocationSample(.init(latitude: fix.coordinate.latitude, longitude: fix.coordinate.longitude), altitude: fix.altitude, accuracy: fix.horizontalAccuracy))
        }
    }
}

import SwiftUI
import SwiftData

@main
struct JunoGPSApp: App {
    var body: some Scene {
        WindowGroup {
            RootView().preferredColorScheme(.dark)
        }
        .modelContainer(for: [SavedPlace.self, SavedRoute.self, LocationSample.self, Routine.self, DeviceRecord.self, UserPreferences.self])
    }
}

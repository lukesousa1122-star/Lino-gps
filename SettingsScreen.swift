import SwiftUI
import StoreKit
import UIKit

struct SettingsScreen: View {
    @ObservedObject var location: LocationService
    @ObservedObject var subscription: SubscriptionService
    @State private var showPrivacy = false
    @AppStorage("juno.saveHistory") private var saveHistory = true
    var body: some View {
        NavigationStack {
            List {
                Section("Preferences") {
                    NavigationLink("Map & display") {
                        Form {
                            LabeledContent("Theme", value: "Dark Juno")
                            LabeledContent("Map", value: "Apple MapKit")
                            Text("Map style and units preferences are planned for the next settings pass.")
                        }.navigationTitle("Map preferences")
                    }
                    NavigationLink("Coordinate tools", destination: CoordinateToolsScreen())
                    NavigationLink("Account management", destination: AccountScreen())
                    NavigationLink("Help & support", destination: HelpScreen())
                }
                Section("Location history") {
                    Toggle("Save location history", isOn: $saveHistory)
                    Text("Only actual Core Location fixes are recorded. Juno does not store simulated preview positions as device history.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Location permissions") {
                    LabeledContent("Permission", value: location.authorizationLabel)
                    Button("Request location permission") { location.requestPermission() }
                    Button("Open iOS Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                }
                Section("Juno PRO") {
                    LabeledContent("Plan", value: subscription.isPro ? "PRO" : "Free")
                    if let product = subscription.products.first {
                        LabeledContent("Monthly", value: product.displayPrice)
                        Button("Subscribe") { Task { await subscription.purchase() } }
                    } else {
                        Text("Configure com.juno.gps.pro.monthly in App Store Connect. €4.99 is the intended tier; StoreKit supplies localized pricing.")
                    }
                    Button("Restore purchases") { Task { await subscription.restore() } }
                    Text(subscription.statusMessage).font(.caption).foregroundStyle(.secondary)
                    Text("Manage or cancel in iOS Settings → Apple Account → Subscriptions.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Privacy & compatibility") {
                    Button("Privacy information") { showPrivacy = true }
                    NavigationLink("System location compatibility") {
                        List {
                            Text("Juno cannot change the system location delivered to other apps on a standard, non-jailbroken iPhone.")
                            Text("The supplied reference ZIP attempts a local VPN proxy that intercepts encrypted Wi-Fi positioning traffic using a user-installed trusted CA certificate. This is not a public Core Location API, is brittle and security-sensitive, and can affect TLS trust. Juno does not silently install a root CA or intercept unrelated app traffic.")
                            Text("Xcode GPX simulation is a developer testing feature, not a runtime API available to App Store apps.")
                            Text("External GNSS hardware requires an explicit supported accessory protocol and compatible receiving apps; it is not a universal location override.")
                        }.navigationTitle("Compatibility")
                    }
                }
                Section("About") {
                    LabeledContent("App", value: "Juno GPS")
                    LabeledContent("Version", value: "1.1")
                }
            }.navigationTitle("Settings")
            .alert("Privacy", isPresented: $showPrivacy) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Location permission is used to show your position. Saved places and routes are stored locally with SwiftData. AI messages are sent only to the configured HTTPS backend. Provide a complete privacy policy before public release.")
            }
        }
    }
}

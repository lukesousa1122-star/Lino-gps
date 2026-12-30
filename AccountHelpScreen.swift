import SwiftUI

struct AccountScreen: View {
    var body: some View {
        List {
            Section("Account") {
                Label("Local-only mode", systemImage: "person.crop.circle")
                Text("Juno's current build does not create user accounts or sync data to a server. Saved locations remain on this device.")
            }
            Section("Before enabling accounts") {
                Text("A production account system needs a chosen identity provider, backend, account deletion workflow, privacy policy, and secure token storage. No account backend credentials or provider were supplied.")
            }
        }.navigationTitle("Account")
    }
}

struct HelpScreen: View {
    var body: some View {
        List {
            Section("Location accuracy") {
                Text("Accuracy depends on device sensors, sky visibility, Wi-Fi and cellular positioning. An app cannot force a more accurate GPS fix.")
            }
            Section("Location simulation") {
                Text("Juno's in-app preview changes only the marker and playback state inside Juno. Xcode GPX simulation is for developer testing while attached to Xcode.")
            }
            Section("Permissions") {
                Text("Allow Location While Using the App in iOS Settings. Juno does not need Always permission for the included functionality.")
            }
            Section("Support") {
                Text("No support website or support email was provided. Configure a real support contact before App Store submission.")
            }
        }.navigationTitle("Help & support")
    }
}

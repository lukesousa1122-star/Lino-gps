import SwiftUI
import SwiftData

struct DevicesScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DeviceRecord.displayName) private var devices: [DeviceRecord]
    @State private var name = ""
    @State private var vendor = ""
    @State private var model = ""
    @State private var notes = ""
    var body: some View {
        NavigationStack {
            List {
                Section("Register hardware") {
                    TextField("Device name", text: $name)
                    TextField("Manufacturer", text: $vendor)
                    TextField("Model", text: $model)
                    TextField("Notes / connection protocol", text: $notes)
                    Button("Save device record") {
                        guard !name.isEmpty else { return }
                        context.insert(DeviceRecord(displayName: name, vendor: vendor, model: model, notes: notes))
                        name = ""; vendor = ""; model = ""; notes = ""
                    }
                }
                Section("Registered devices") {
                    if devices.isEmpty { ContentUnavailableView("No devices registered", systemImage: "cable.connector", description: Text("Add a hardware record to keep track of supported accessories.")) }
                    ForEach(devices) { device in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(device.displayName).font(.headline)
                            Text([device.vendor, device.model].filter { !$0.isEmpty }.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary)
                            Label("Not connected — no supported accessory adapter configured", systemImage: "circle.dashed")
                                .font(.caption2).foregroundStyle(.orange)
                            if !device.notes.isEmpty { Text(device.notes).font(.caption2).foregroundStyle(.secondary) }
                        }
                    }.onDelete { offsets in offsets.map { devices[$0] }.forEach(context.delete) }
                }
                Section("Connection requirements") {
                    Text("No hardware model or protocol was included in the supplied reference. Juno does not scan for, pair with, or claim to control devices until a real adapter and successful handshake are implemented.")
                }
            }.navigationTitle("Devices")
        }
    }
}

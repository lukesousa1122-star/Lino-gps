import SwiftUI

struct CoordinateToolsScreen: View {
    @State private var input = ""
    @State private var output = ""
    @State private var source = "WGS-84"
    @State private var target = "GCJ-02"
    @State private var error: String?
    var body: some View {
        Form {
            Section("Coordinate conversion") {
                TextField("Latitude, longitude", text: $input).textInputAutocapitalization(.never).autocorrectionDisabled()
                Picker("From", selection: $source) { Text("WGS-84").tag("WGS-84"); Text("GCJ-02").tag("GCJ-02") }
                Picker("To", selection: $target) { Text("WGS-84").tag("WGS-84"); Text("GCJ-02").tag("GCJ-02") }
                Button("Convert") {
                    do {
                        let p = try CoordinateCodec.parse(input)
                        let converted = source == target ? p : (source == "WGS-84" ? CoordinateTransform.wgs84ToGCJ02(p) : CoordinateTransform.gcj02ToWGS84(p))
                        output = CoordinateCodec.decimal(converted); error = nil
                    } catch { self.error = error.localizedDescription }
                }
            }
            if !output.isEmpty { Section("Result") { Text(output).font(.system(.body, design: .monospaced)); ShareLink(item: output) } }
            if let error { Text(error).foregroundStyle(.red) }
            Section { Text("GCJ-02 is a regional coordinate transform used by some mapping providers in mainland China. It is not a universal GPS datum conversion.") }
        }.navigationTitle("Coordinate tools")
    }
}

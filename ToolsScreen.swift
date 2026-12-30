import SwiftUI

struct ToolsScreen: View {
    @ObservedObject var simulation: SimulationService
    @ObservedObject var location: LocationService
    @State private var joystickX = 0.0
    @State private var joystickY = 0.0
    private let modes = ["Direct", "Drive", "Fly", "Walk Around", "Joystick", "Route"]
    var body: some View {
        NavigationStack {
            List {
                Section("Simulation compatibility") {
                    Label("In-app preview only", systemImage: "info.circle").foregroundStyle(.orange)
                    Text("An ordinary iOS app cannot replace the system location received by other apps. Juno's playback controls affect Juno only.")
                    LabeledContent("Real location permission", value: location.authorizationLabel)
                    LabeledContent("Preview state", value: simulation.state.rawValue)
                    LabeledContent("Selected point", value: CoordinateCodec.decimal(simulation.selected))
                }
                Section("Movement modes") {
                    Picker("Mode", selection: $simulation.mode) { ForEach(modes, id: \.self) { Text($0) } }
                    if simulation.mode == "Joystick" {
                        VStack(spacing: 12) {
                            Text("Joystick preview")
                            ZStack {
                                Circle().fill(.gray.opacity(0.2)).frame(width: 190, height: 190)
                                Circle().stroke(.white.opacity(0.4), lineWidth: 1).frame(width: 190, height: 190)
                                Circle().fill(.white).frame(width: 58, height: 58).offset(x: joystickX, y: joystickY)
                            }.frame(maxWidth: .infinity)
                            .gesture(DragGesture().onChanged { v in
                                joystickX = min(60, max(-60, v.translation.width))
                                joystickY = min(60, max(-60, v.translation.height))
                                simulation.nudge(eastMeters: joystickX * 0.12, northMeters: -joystickY * 0.12)
                            }.onEnded { _ in withAnimation(.spring()) { joystickX = 0; joystickY = 0 } })
                            Text("Touch input is a visual control preview; no device location is injected.")
                                .font(.caption2).foregroundStyle(.secondary)
                        }.padding(.vertical)
                    }
                }
                Section("Playback controls") {
                    HStack {
                        Button {
                            let origin = location.location.map { CoordinatePoint(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude) }
                            simulation.start(from: origin)
                        } label: { Label("Start", systemImage: "play.fill") }.disabled(simulation.state == .running)
                        Spacer()
                        Button { simulation.pause() } label: { Label("Pause", systemImage: "pause.fill") }.disabled(simulation.state != .running)
                        Spacer()
                        Button { simulation.resume() } label: { Label("Resume", systemImage: "playpause") }.disabled(simulation.state != .paused)
                        Spacer()
                        Button(role: .destructive) { simulation.stop() } label: { Label("Stop", systemImage: "stop.fill") }
                    }.buttonStyle(.borderless)
                }
                Section("More tools") {
                    NavigationLink("Route editor", destination: RouteEditorScreen(simulation: simulation))
                    NavigationLink("Scheduled routines", destination: RoutinesScreen())
                    NavigationLink("Coordinate conversion", destination: CoordinateToolsScreen())
                }
                Section("Xcode developer testing") {
                    Text("Use Xcode → Debug → Simulate Location with a GPX file while the development app is attached. This is not a runtime API for an App Store app.")
                }
            }.navigationTitle("GPS Tools")
        }
    }
}

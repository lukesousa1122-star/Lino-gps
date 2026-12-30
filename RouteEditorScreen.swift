import SwiftUI
import SwiftData
import MapKit

struct RouteEditorScreen: View {
    @ObservedObject var simulation: SimulationService
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedRoute.createdAt, order: .reverse) private var savedRoutes: [SavedRoute]
    @StateObject private var planner = RoutePlanner()
    @State private var coordinate = ""
    @State private var routeName = "My route"
    @State private var speed = 1.4
    @State private var selectedRoute: SavedRoute?
    @State private var showExport = false

    var body: some View {
        List {
            Section("Add waypoint") {
                TextField("Latitude, longitude", text: $coordinate).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Add coordinate") {
                    if let p = try? CoordinateCodec.parse(coordinate) { planner.add(p); coordinate = "" }
                }
            }
            Section("Waypoints · \(planner.waypoints.count)") {
                if planner.waypoints.isEmpty { Text("Add coordinates to build a route.").foregroundStyle(.secondary) }
                ForEach(Array(planner.waypoints.enumerated()), id: \.offset) { index, point in
                    HStack {
                        Text("\(index + 1).")
                        Text(CoordinateCodec.decimal(point)).font(.caption.monospaced())
                    }
                }.onDelete(perform: planner.remove).onMove(perform: planner.move)
                Button("Clear waypoints", role: .destructive) { planner.clear() }
            }
            Section("Route options") {
                TextField("Route name", text: $routeName)
                VStack(alignment: .leading) {
                    Text("Preview speed: \(speed, specifier: "%.1f") m/s")
                    Slider(value: $speed, in: 0.5...30, step: 0.5)
                }
                Button { Task { await planner.calculateDrivingRoute() } } label: {
                    if planner.isLoading { ProgressView() } else { Label("Calculate road route", systemImage: "car") }
                }.disabled(planner.waypoints.count < 2 || planner.isLoading)
                if let error = planner.error { Text(error).font(.caption).foregroundStyle(.red) }
                Button("Preview route in Juno") {
                    simulation.speed = speed
                    simulation.start(route: planner.waypoints)
                }.disabled(planner.waypoints.isEmpty)
                Button("Save route") {
                    guard !planner.waypoints.isEmpty else { return }
                    context.insert(SavedRoute(name: routeName, points: planner.waypoints, speed: speed))
                }.disabled(planner.waypoints.isEmpty)
                ShareLink(item: GPXDocument.encode(points: planner.waypoints, name: routeName)) {
                    Label("Export GPX", systemImage: "square.and.arrow.up")
                }.disabled(planner.waypoints.isEmpty)
            }
            Section("Saved routes") {
                ForEach(savedRoutes) { route in
                    Button {
                        selectedRoute = route
                        planner.waypoints = route.points
                        routeName = route.name
                        speed = route.speedMetersPerSecond
                    } label: {
                        VStack(alignment: .leading) { Text(route.name); Text("\(route.points.count) waypoints").font(.caption).foregroundStyle(.secondary) }
                    }.buttonStyle(.plain)
                }.onDelete { offsets in offsets.map { savedRoutes[$0] }.forEach(context.delete) }
            }
        }
        .navigationTitle("Route editor")
        .toolbar { EditButton() }
    }
}

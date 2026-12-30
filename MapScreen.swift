import SwiftUI
import MapKit
import SwiftData

struct MapScreen: View {
    @ObservedObject var location: LocationService
    @ObservedObject var simulation: SimulationService
    @ObservedObject var search: PlaceSearchService
    @Environment(\.modelContext) private var context
    @State private var camera: MapCameraPosition = .automatic
    @State private var query = ""
    @State private var selectedName = "Pinned location"
    @State private var showCoordinate = false
    @State private var coordinateText = ""

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MapReader { proxy in
                    Map(position: $camera) {
                        if let loc = location.location {
                            Annotation("You", coordinate: loc.coordinate) {
                                Image(systemName: "location.fill").foregroundStyle(.cyan)
                                    .padding(8).background(.black, in: Circle())
                            }
                        }
                        Annotation("Juno selection", coordinate: CLLocationCoordinate2D(latitude: simulation.selected.latitude, longitude: simulation.selected.longitude)) {
                            Image(systemName: "scope").font(.title).foregroundStyle(.white).shadow(radius: 5)
                        }
                        if let playback = simulation.playbackCoordinate {
                            Annotation("Preview", coordinate: CLLocationCoordinate2D(latitude: playback.latitude, longitude: playback.longitude)) {
                                Image(systemName: "figure.walk").foregroundStyle(.green).font(.title)
                            }
                        }
                    }
                    .mapStyle(.standard(elevation: .realistic))
                    .onTapGesture(coordinateSpace: .local) { point in
                        guard let coordinate = proxy.convert(point, from: .local) else { return }
                        simulation.select(.init(latitude: coordinate.latitude, longitude: coordinate.longitude))
                        selectedName = "Map selection"
                    }
                }
                VStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search places or lat, lon", text: $query)
                            .submitLabel(.search)
                            .onSubmit { Task { await search.search(query) } }
                        if search.isSearching { ProgressView() }
                    }.padding(13).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    if let error = search.error { Text(error).font(.caption).foregroundStyle(.orange) }
                    if !search.results.isEmpty {
                        ForEach(Array(search.results.prefix(4).enumerated()), id: \.offset) { _, item in
                            Button {
                                let c = item.placemark.coordinate
                                simulation.select(.init(latitude: c.latitude, longitude: c.longitude))
                                selectedName = item.name ?? "Search result"
                                camera = .region(.init(center: c, span: .init(latitudeDelta: 0.04, longitudeDelta: 0.04)))
                                search.results = []
                            } label: {
                                HStack { Text(item.name ?? "Location"); Spacer(); Image(systemName: "arrow.up.left") }
                                    .padding(10).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                            }.buttonStyle(.plain)
                        }
                    }
                }.padding().frame(maxHeight: .infinity, alignment: .top)
                VStack(spacing: 12) {
                    HStack {
                        Button {
                            if let loc = location.location {
                                camera = .region(.init(center: loc.coordinate, span: .init(latitudeDelta: 0.02, longitudeDelta: 0.02)))
                            } else { location.startUpdates() }
                        } label: { Label("My location", systemImage: "location.fill") }
                        Spacer()
                        Button { showCoordinate = true } label: { Label("Coordinates", systemImage: "number") }
                    }
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(selectedName).font(.headline)
                            Text(CoordinateCodec.decimal(simulation.selected)).font(.system(.caption, design: .monospaced)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { saveSelected() } label: { Image(systemName: "bookmark").font(.title2) }
                        ShareLink(item: CoordinateCodec.decimal(simulation.selected)) { Image(systemName: "square.and.arrow.up").font(.title2) }
                    }
                    if let loc = location.location {
                        HStack {
                            metric("ALTITUDE", "\(Int(loc.altitude)) m")
                            metric("ACCURACY", loc.horizontalAccuracy >= 0 ? "±\(Int(loc.horizontalAccuracy)) m" : "Unavailable")
                            metric("PERMISSION", location.authorizationLabel)
                        }
                    } else {
                        Text("Location: \(location.authorizationLabel)").font(.caption).foregroundStyle(.secondary)
                    }
                }.padding().background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20)).padding()
            }
            .navigationTitle("JUNO GPS")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Image(systemName: "location.circle").font(.title2) } }
            .sheet(isPresented: $showCoordinate) {
                NavigationStack {
                    Form {
                        TextField("Latitude, longitude", text: $coordinateText)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        Button("Set selected location") {
                            if let point = try? CoordinateCodec.parse(coordinateText) {
                                simulation.select(point); selectedName = "Manual coordinate"
                                camera = .region(.init(center: CLLocationCoordinate2D(latitude: point.latitude, longitude: point.longitude), span: .init(latitudeDelta: 0.03, longitudeDelta: 0.03)))
                                showCoordinate = false
                            }
                        }
                    }.navigationTitle("Coordinate editor")
                        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { showCoordinate = false } } }
                }.presentationDetents([.medium])
            }
            .onAppear { location.startUpdates() }
        }
    }
    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.system(size: 9, weight: .bold)).foregroundStyle(.secondary)
            Text(value).font(.caption.monospaced())
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private func saveSelected() {
        context.insert(SavedPlace(name: selectedName, latitude: simulation.selected.latitude, longitude: simulation.selected.longitude, isFavorite: true))
    }
}

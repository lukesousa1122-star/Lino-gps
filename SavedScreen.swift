import SwiftUI
import SwiftData

struct SavedScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedPlace.createdAt, order: .reverse) private var places: [SavedPlace]
    @Query(sort: \SavedRoute.createdAt, order: .reverse) private var routes: [SavedRoute]
    @Query(sort: \LocationSample.recordedAt, order: .reverse) private var history: [LocationSample]
    var body: some View {
        NavigationStack {
            List {
                Section("Favourite & saved locations") {
                    if places.isEmpty { ContentUnavailableView("No saved places", systemImage: "bookmark", description: Text("Save a selected coordinate from the map.")) }
                    ForEach(places) { place in
                        VStack(alignment: .leading) {
                            Text(place.name)
                            Text(CoordinateCodec.decimal(.init(latitude: place.latitude, longitude: place.longitude))).font(.caption.monospaced()).foregroundStyle(.secondary)
                            ShareLink(item: CoordinateCodec.decimal(.init(latitude: place.latitude, longitude: place.longitude))) { Label("Share coordinates", systemImage: "square.and.arrow.up").font(.caption) }
                        }
                    }.onDelete { offsets in offsets.map { places[$0] }.forEach(context.delete) }
                }
                Section("Saved routes") {
                    if routes.isEmpty { Text("No routes saved yet.").foregroundStyle(.secondary) }
                    ForEach(routes) { route in
                        VStack(alignment: .leading) {
                            Text(route.name)
                            Text("\(route.points.count) waypoints · \(route.speedMetersPerSecond, specifier: "%.1f") m/s").font(.caption).foregroundStyle(.secondary)
                            ShareLink(item: GPXDocument.encode(points: route.points, name: route.name)) { Label("Export GPX", systemImage: "square.and.arrow.up").font(.caption) }
                        }
                    }.onDelete { offsets in offsets.map { routes[$0] }.forEach(context.delete) }
                }
                Section("Location history") {
                    if history.isEmpty { Text("No location history stored.").foregroundStyle(.secondary) }
                    ForEach(history.prefix(100)) { sample in
                        VStack(alignment: .leading) {
                            Text(CoordinateCodec.decimal(.init(latitude: sample.latitude, longitude: sample.longitude))).font(.caption.monospaced())
                            Text(sample.recordedAt.formatted(date: .abbreviated, time: .shortened)).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    if !history.isEmpty {
                        ShareLink(item: history.map { CoordinateCodec.decimal(.init(latitude: $0.latitude, longitude: $0.longitude)) }.joined(separator: "\n")) {
                            Label("Export history as text", systemImage: "square.and.arrow.up")
                        }
                        Button("Clear history", role: .destructive) { history.forEach(context.delete) }
                    }
                }
            }.navigationTitle("Your places")
        }
    }
}

import Foundation
import MapKit

@MainActor final class PlaceSearchService: ObservableObject {
    @Published var results: [MKMapItem] = []
    @Published var isSearching = false
    @Published var error: String?
    func search(_ query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { results = []; return }
        if let point = try? CoordinateCodec.parse(trimmed) {
            let item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: point.latitude, longitude: point.longitude)))
            item.name = "Coordinate"
            results = [item]; return
        }
        isSearching = true; defer { isSearching = false }
        do {
            let request = MKLocalSearch.Request(); request.naturalLanguageQuery = trimmed
            request.resultTypes = [.address, .pointOfInterest]
            results = try await MKLocalSearch(request: request).start().mapItems
            error = results.isEmpty ? "No matching places found." : nil
        } catch { self.error = error.localizedDescription }
    }
}

import Foundation
import CoreLocation
import MapKit
import Combine

@MainActor final class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var authorization: CLAuthorizationStatus = .notDetermined
    @Published var location: CLLocation?
    @Published var errorMessage: String?
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorization = manager.authorizationStatus
    }
    func requestPermission() { manager.requestWhenInUseAuthorization() }
    func startUpdates() {
        guard authorization == .authorizedWhenInUse || authorization == .authorizedAlways else {
            requestPermission(); return
        }
        manager.startUpdatingLocation()
    }
    func stopUpdates() { manager.stopUpdatingLocation() }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if authorization == .authorizedWhenInUse || authorization == .authorizedAlways { manager.startUpdatingLocation() }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last; errorMessage = nil
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = error.localizedDescription
    }
    var authorizationLabel: String {
        switch authorization {
        case .authorizedAlways: "Always"
        case .authorizedWhenInUse: "While Using"
        case .denied: "Denied"
        case .restricted: "Restricted"
        case .notDetermined: "Not Requested"
        @unknown default: "Unknown"
        }
    }
}

enum CoordinateCodec {
    static func parse(_ text: String) throws -> CoordinatePoint {
        let pieces = text.split(whereSeparator: { $0 == "," || $0 == " " || $0 == ";" })
        guard pieces.count == 2, let lat = Double(pieces[0]), let lon = Double(pieces[1]),
              (-90...90).contains(lat), (-180...180).contains(lon) else {
            throw CoordinateError.invalid
        }
        return CoordinatePoint(latitude: lat, longitude: lon)
    }
    static func decimal(_ point: CoordinatePoint) -> String {
        String(format: "%.6f, %.6f", point.latitude, point.longitude)
    }
    enum CoordinateError: LocalizedError {
        case invalid
        var errorDescription: String? { "Enter latitude and longitude as decimal degrees (for example: 52.5200, 13.4050)." }
    }
}

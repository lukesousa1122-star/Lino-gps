import Foundation
import SwiftUI
import MapKit
import Combine
import UserNotifications
import CoreLocation

@MainActor final class RoutePlanner: ObservableObject {
    @Published var waypoints: [CoordinatePoint] = []
    @Published var routeLine: MKRoute?
    @Published var isLoading = false
    @Published var error: String?

    func add(_ point: CoordinatePoint) { waypoints.append(point); routeLine = nil }
    func remove(at offsets: IndexSet) { waypoints.remove(atOffsets: offsets); routeLine = nil }
    func move(from source: IndexSet, to destination: Int) { waypoints.move(fromOffsets: source, toOffset: destination); routeLine = nil }
    func clear() { waypoints.removeAll(); routeLine = nil }

    func calculateDrivingRoute() async {
        guard waypoints.count >= 2 else { error = "Add at least two waypoints."; return }
        isLoading = true; defer { isLoading = false }
        var combined: MKRoute?
        for index in 0..<(waypoints.count - 1) {
            let request = MKDirections.Request()
            request.transportType = .automobile
            request.source = MKMapItem(placemark: MKPlacemark(coordinate: .init(latitude: waypoints[index].latitude, longitude: waypoints[index].longitude)))
            request.destination = MKMapItem(placemark: MKPlacemark(coordinate: .init(latitude: waypoints[index + 1].latitude, longitude: waypoints[index + 1].longitude)))
            do {
                let response = try await MKDirections(request: request).calculate()
                guard let route = response.routes.first else { throw RouteError.noRoute }
                combined = route
            } catch { self.error = error.localizedDescription; return }
        }
        routeLine = combined
        error = combined == nil ? "No route found." : nil
    }
    enum RouteError: LocalizedError {
        case noRoute
        var errorDescription: String? { "No drivable route was found between one of the waypoint pairs." }
    }
}

enum CoordinateTransform {
    // GCJ-02 conversion is included for interoperability with mapping data in mainland China.
    private static let a = 6378245.0
    private static let ee = 0.00669342162296594323
    static func wgs84ToGCJ02(_ p: CoordinatePoint) -> CoordinatePoint {
        guard (73.66...135.05).contains(p.longitude), (3.86...53.55).contains(p.latitude) else { return p }
        let x = p.longitude - 105, y = p.latitude - 35
        var dLat = transformLat(x, y), dLon = transformLon(x, y)
        let rad = p.latitude / 180 * .pi, magic = 1 - ee * sin(rad) * sin(rad), root = sqrt(magic)
        dLat = dLat * 180 / ((a * (1 - ee)) / (magic * root) * .pi)
        dLon = dLon * 180 / (a / root * cos(rad) * .pi)
        return .init(latitude: p.latitude + dLat, longitude: p.longitude + dLon)
    }
    static func gcj02ToWGS84(_ p: CoordinatePoint) -> CoordinatePoint {
        let shifted = wgs84ToGCJ02(p)
        return .init(latitude: p.latitude * 2 - shifted.latitude, longitude: p.longitude * 2 - shifted.longitude)
    }
    private static func transformLat(_ x: Double, _ y: Double) -> Double {
        var r = -100 + 2*x + 3*y + 0.2*y*y + 0.1*x*y + 0.2*sqrt(abs(x))
        r += (20*sin(6*x*Double.pi)+20*sin(2*x*Double.pi))*2/3
        r += (20*sin(y*Double.pi)+40*sin(y/3*Double.pi))*2/3
        r += (160*sin(y/12*Double.pi)+320*sin(y*Double.pi/30))*2/3
        return r
    }
    private static func transformLon(_ x: Double, _ y: Double) -> Double {
        var r = 300+x+2*y+0.1*x*x+0.1*x*y+0.1*sqrt(abs(x))
        r += (20*sin(6*x*Double.pi)+20*sin(2*x*Double.pi))*2/3
        r += (20*sin(x*Double.pi)+40*sin(x/3*Double.pi))*2/3
        r += (150*sin(x/12*Double.pi)+300*sin(x/30*Double.pi))*2/3
        return r
    }
}


enum RoutineScheduler {
    static func requestPermission() async throws {
        let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        if !granted {
            throw NSError(domain: "JunoNotifications", code: 1, userInfo: [NSLocalizedDescriptionKey: "Notifications were not authorized."])
        }
    }
    static func schedule(_ routine: Routine) async throws {
        cancel(routine)
        let days = routine.repeatDays.isEmpty ? [Int?](arrayLiteral: nil) : routine.repeatDays.map(Optional.some)
        for day in days {
            let content = UNMutableNotificationContent()
            content.title = "Juno GPS routine"
            content.body = "\(routine.title) is scheduled. Open Juno to review and start its in-app preview."
            content.sound = .default
            var components = DateComponents()
            components.hour = routine.startHour
            components.minute = routine.startMinute
            if let day { components.weekday = day }
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: day != nil)
            let suffix = day.map { "-weekday-\($0)" } ?? "-once"
            let request = UNNotificationRequest(identifier: routine.id.uuidString + suffix, content: content, trigger: trigger)
            try await UNUserNotificationCenter.current().add(request)
        }
    }
    static func cancel(_ routine: Routine) {
        let ids = [routine.id.uuidString + "-once"] + (1...7).map { routine.id.uuidString + "-weekday-\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
}

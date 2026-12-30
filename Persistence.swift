import Foundation
import SwiftData

@Model final class SavedPlace {
    var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var isFavorite: Bool
    init(name: String, latitude: Double, longitude: Double, isFavorite: Bool = false) {
        self.id = UUID(); self.name = name
        self.latitude = latitude; self.longitude = longitude
        self.createdAt = .now; self.isFavorite = isFavorite
    }
}

@Model final class SavedRoute {
    var id: UUID
    var name: String
    var encodedWaypoints: Data
    var speedMetersPerSecond: Double
    var createdAt: Date
    init(name: String, points: [CoordinatePoint], speed: Double = 1.4) {
        self.id = UUID(); self.name = name
        self.encodedWaypoints = (try? JSONEncoder().encode(points)) ?? Data()
        self.speedMetersPerSecond = speed; self.createdAt = .now
    }
    var points: [CoordinatePoint] { (try? JSONDecoder().decode([CoordinatePoint].self, from: encodedWaypoints)) ?? [] }
}

@Model final class LocationSample {
    var id: UUID
    var latitude: Double
    var longitude: Double
    var altitude: Double
    var accuracy: Double
    var recordedAt: Date
    init(_ coordinate: CoordinatePoint, altitude: Double = 0, accuracy: Double = -1) {
        id = UUID(); latitude = coordinate.latitude; longitude = coordinate.longitude
        self.altitude = altitude; self.accuracy = accuracy; recordedAt = .now
    }
}

@Model final class Routine {
    var id: UUID
    var title: String
    var coordinateData: Data
    var enabled: Bool
    var startHour: Int
    var startMinute: Int
    var repeatDays: [Int]
    init(title: String, point: CoordinatePoint, hour: Int = 9, minute: Int = 0, repeatDays: [Int] = []) {
        id = UUID(); self.title = title
        coordinateData = (try? JSONEncoder().encode(point)) ?? Data()
        enabled = false; startHour = hour; startMinute = minute; self.repeatDays = repeatDays
    }
    var point: CoordinatePoint { (try? JSONDecoder().decode(CoordinatePoint.self, from: coordinateData)) ?? .zero }
}

struct CoordinatePoint: Codable, Hashable, Identifiable {
    var id = UUID()
    var latitude: Double
    var longitude: Double
    static let zero = CoordinatePoint(latitude: 0, longitude: 0)
    var clamped: CoordinatePoint {
        CoordinatePoint(latitude: min(90, max(-90, latitude)), longitude: min(180, max(-180, longitude)))
    }
}

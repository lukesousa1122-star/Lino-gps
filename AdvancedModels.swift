import Foundation
import SwiftData

@Model final class DeviceRecord {
    var id: UUID
    var displayName: String
    var vendor: String
    var model: String
    var identifier: String
    var connectionKind: String
    var lastSeen: Date?
    var isPaired: Bool
    var notes: String
    init(displayName: String, vendor: String = "", model: String = "", identifier: String = "", connectionKind: String = "Not connected", notes: String = "") {
        id = UUID(); self.displayName = displayName; self.vendor = vendor
        self.model = model; self.identifier = identifier
        self.connectionKind = connectionKind; self.notes = notes
        lastSeen = nil; isPaired = false
    }
}

@Model final class UserPreferences {
    var id: UUID
    var distanceUnit: String
    var speedUnit: String
    var mapStyle: String
    var saveHistory: Bool
    var historyLimit: Int
    init() {
        id = UUID(); distanceUnit = "Kilometers"; speedUnit = "km/h"
        mapStyle = "Standard"; saveHistory = true; historyLimit = 500
    }
}

struct GPXDocument {
    static func encode(points: [CoordinatePoint], name: String) -> String {
        let safeName = name.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
        let waypoints = points.map {
            String(format: "  <wpt lat=\"%.8f\" lon=\"%.8f\"><name>Waypoint</name></wpt>", $0.latitude, $0.longitude)
        }.joined(separator: "\n")
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="Juno GPS" xmlns="http://www.topografix.com/GPX/1/1">
        <metadata><name>\(safeName)</name></metadata>
        \(waypoints)
        </gpx>
        """
    }
}

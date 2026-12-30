import XCTest
@testable import JunoGPS

final class AdvancedFeatureTests: XCTestCase {
    func testGCJConversionOutsideChinaIsIdentity() {
        let point = CoordinatePoint(latitude: 52.52, longitude: 13.405)
        XCTAssertEqual(CoordinateTransform.wgs84ToGCJ02(point), point)
        XCTAssertEqual(CoordinateTransform.gcj02ToWGS84(point), point)
    }
    func testGPXContainsWaypoints() {
        let xml = GPXDocument.encode(points: [.init(latitude: 1, longitude: 2)], name: "Test")
        XCTAssertTrue(xml.contains("<wpt lat=\"1.00000000\" lon=\"2.00000000\">"))
    }
}

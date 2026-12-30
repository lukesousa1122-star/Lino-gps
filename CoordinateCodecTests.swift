import XCTest
@testable import JunoGPS

final class CoordinateCodecTests: XCTestCase {
    func testParsesValidCoordinate() throws {
        let point = try CoordinateCodec.parse("52.5200, 13.4050")
        XCTAssertEqual(point.latitude, 52.52, accuracy: 0.000001)
        XCTAssertEqual(point.longitude, 13.405, accuracy: 0.000001)
    }
    func testRejectsOutOfRangeLatitude() {
        XCTAssertThrowsError(try CoordinateCodec.parse("91, 0"))
    }
}

import CoreLocation
import XCTest

// The pure parts of the watched places, checked with no app and no house.
// Every place here is invented. Run by scripts/places.sh.
final class PlacesTests: XCTestCase {
    private let museum = WatchedPlace(id: "the-museum", lat: 10.5, lon: 20.25, r: 150)
    private let garden = WatchedPlace(id: "the-garden", lat: 11, lon: 21, r: 200)
    private let noon = ISO8601DateFormatter().date(from: "2026-12-25T12:00:00Z")!

    private func body(_ fix: Fix) throws -> [String: AnyHashable] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(fix)) as? [String: AnyHashable])
    }

    private func place(ago seconds: TimeInterval, accuracy: Double = 12) -> CLLocation {
        CLLocation(coordinate: .init(latitude: 10.501, longitude: 20.251), altitude: 0,
                   horizontalAccuracy: accuracy, verticalAccuracy: -1, timestamp: noon.addingTimeInterval(-seconds))
    }

    func testTheListIsRead() throws {
        let data = Data(#"{"tag": "ab12", "places": [{"id": "the-museum", "lat": 10.5, "lon": 20.25, "r": 150}]}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(HousePlaces.self, from: data), HousePlaces(tag: "ab12", places: [museum]))
    }

    func testAnEmptyListIsAnAnswer() throws {
        let data = Data(#"{"tag": null, "places": []}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(HousePlaces.self, from: data), HousePlaces(tag: nil, places: []))
    }

    func testTheSetIsReplaced() {
        let change = WatchedPlace.change(from: [museum], to: [garden])
        XCTAssertEqual(change.remove, ["the-museum"])
        XCTAssertEqual(change.add, [garden])
    }

    func testTheSameSetIsLeftAlone() {
        let change = WatchedPlace.change(from: [museum, garden], to: [garden, museum])
        XCTAssertEqual(change.remove, [])
        XCTAssertEqual(change.add, [])
    }

    func testAMovedCircleIsWatchedAnew() {
        let wider = WatchedPlace(id: "the-museum", lat: 10.5, lon: 20.25, r: 300)
        let change = WatchedPlace.change(from: [museum, garden], to: [wider, garden])
        XCTAssertEqual(change.remove, ["the-museum"])
        XCTAssertEqual(change.add, [wider])
    }

    func testAnEmptyListLetsAllGo() {
        XCTAssertEqual(WatchedPlace.change(from: [museum, garden], to: []).remove, ["the-museum", "the-garden"])
    }

    func testAnEnterCarriesAFreshFix() throws {
        XCTAssertEqual(try body(.crossing(of: museum, entered: true, at: noon, last: place(ago: 119))), [
            "lat": 10.501, "lon": 20.251, "acc": 12.0, "at": "2026-12-25T12:00:00Z", "kind": "enter", "name": "the-museum",
        ])
    }

    func testAnExitWithNoFreshFixCarriesTheCentre() throws {
        let centre: [String: AnyHashable] = [
            "lat": 10.5, "lon": 20.25, "acc": 150.0, "at": "2026-12-25T12:00:00Z", "kind": "exit", "name": "the-museum",
        ]
        for last in [nil, place(ago: 121), place(ago: 5, accuracy: -1)] {
            XCTAssertEqual(try body(.crossing(of: museum, entered: false, at: noon, last: last)), centre)
        }
    }

    func testOnlyAChangeIsACrossing() {
        XCTAssertTrue(Fix.crossed(satisfied: true, inside: false))
        XCTAssertTrue(Fix.crossed(satisfied: false, inside: true))
        XCTAssertFalse(Fix.crossed(satisfied: false, inside: false))
        XCTAssertFalse(Fix.crossed(satisfied: true, inside: true))
    }

    func testAPlainFixSaysNothingNew() throws {
        XCTAssertEqual(try body(Fix(lat: 1, lon: 2, acc: 3, at: "x")).keys.sorted(), ["acc", "at", "lat", "lon"])
    }
}

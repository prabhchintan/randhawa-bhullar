import CoreLocation
import Foundation

// The places the house named, as it lists them, and what a crossing of one
// says. Nothing here asks the phone or the wire for anything, so the walk's
// bundle compiles this file too and checks it alone (PlacesTests).

// GET /v1/places: {"tag", "places": [{"id", "lat", "lon", "r"}]}. An empty
// list is an answer: watch nothing.
struct HousePlaces: Decodable, Equatable {
    let tag: String?
    let places: [WatchedPlace]
}

struct WatchedPlace: Decodable, Equatable {
    let id: String
    let lat: Double
    let lon: Double
    let r: Double

    // The same circle, as near as the phone's own keeping of it can tell.
    func matches(_ other: WatchedPlace) -> Bool {
        id == other.id && abs(lat - other.lat) < 1e-6 && abs(lon - other.lon) < 1e-6 && abs(r - other.r) < 0.5
    }

    // The watched set is replaced, not merged: what the house no longer lists
    // is let go, and a place whose circle moved is let go and watched anew.
    static func change(from held: [WatchedPlace], to listed: [WatchedPlace]) -> (remove: [String], add: [WatchedPlace]) {
        (held.filter { old in !listed.contains { $0.matches(old) } }.map(\.id),
         listed.filter { new in !held.contains { $0.matches(new) } })
    }
}

// What the phone tells POST /v1/location; nil keys are left out.
struct Fix: Encodable, Equatable {
    let lat: Double
    let lon: Double
    let acc: Double
    let at: String
    var kind: String?
    var name: String?
    var arrived: String?
    var departed: String?
    var dwell: Int?

    // A watched circle crossed: "enter" or "exit", and the place's id. Where
    // the phone last knew itself to be when that is within two minutes of the
    // crossing, else the circle's centre, as wide as the circle.
    static func crossing(of place: WatchedPlace, entered: Bool, at date: Date, last: CLLocation?) -> Fix {
        var near: CLLocation?
        if let last, last.horizontalAccuracy >= 0, abs(last.timestamp.timeIntervalSince(date)) < 120 { near = last }
        return Fix(
            lat: near?.coordinate.latitude ?? place.lat,
            lon: near?.coordinate.longitude ?? place.lon,
            acc: near?.horizontalAccuracy ?? place.r,
            at: ISO8601DateFormatter().string(from: date),
            kind: entered ? "enter" : "exit",
            name: place.id)
    }

    // Whether a report is a crossing at all: a first report that he is
    // outside, or any that says again what is already held, is not one.
    static func crossed(satisfied: Bool, inside: Bool) -> Bool { satisfied != inside }
}

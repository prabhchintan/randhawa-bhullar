import CoreLocation
import SwiftUI
import UIKit

// Where he is, told to the house a few times a day so the day's line can say
// at home, at work or out. Significant-change monitoring only: the phone wakes
// the app when it has moved some distance, near free on battery. Each fix goes
// to the house (`POST /v1/location`) and is forgotten; the phone keeps only
// the place the house named and when. With the always permission, each place
// he stays is told too, once on coming and once on leaving (CLVisit, near free
// as well), and the phone watches the circles the house named (GET
// /v1/places, CLMonitor), telling it within about a minute of his crossing
// one, the app open or not. iOS holds the circles; the phone keeps only the
// list's tag, how many, and the ids of those he is inside. Asked for on the
// Settings sheet, never at launch. Made at launch all the same, so a wake in
// the background finds its delegate.
@MainActor
final class Whereabouts: NSObject, ObservableObject {
    static let shared = Whereabouts()

    enum State { case unasked, whileOpen, always, refused }

    @Published private(set) var state: State = .unasked
    // His choice on this phone; the permission alone does not start it.
    @Published private(set) var telling: Bool
    @Published private(set) var place: String?
    @Published private(set) var heard: Date?

    private let manager = CLLocationManager()
    private let defaults = UserDefaults.standard
    private var lastSent: Date?
    // Visits and crossings the house did not hear, held in memory only until
    // the next send, oldest first.
    private var unheard: [Unheard] = []

    private enum Unheard {
        case visit(CLVisit)
        case crossing(Fix)
    }

    // How many places are watched for the house.
    @Published private(set) var watching: Int
    // One monitor for the life of the process, opened again under the same
    // name on every launch; Apple allows one at a time. Letters only: a hyphen
    // in the name ends the app.
    private lazy var monitor = Task { await CLMonitor("HousePlaces") }
    private var listening: Task<Void, Never>?
    // From iOS 18 a monitor speaks to an app that is not open only while this
    // is held. Taken only once Always is given, so it never asks for it.
    private var session: Any?
    private var tending: Task<Void, Never>?
    private var tendingWaits = false

    // The house's eyes in the simulator never tell the house anything.
    private let eyes = ProcessInfo.processInfo.arguments.contains("--house")

    private override init() {
        telling = defaults.bool(forKey: "where.telling")
        place = defaults.string(forKey: "where.place")
        heard = defaults.object(forKey: "where.heard") as? Date
        watching = defaults.integer(forKey: "where.watching")
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        read(manager.authorizationStatus)
        resume()
    }

    // First the while-open permission, then, once that is given, always.
    func tell() {
        telling = true
        defaults.set(true, forKey: "where.telling")
        Keychain.keepAfterFirstUnlock()
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse where !defaults.bool(forKey: "where.askedAlways"):
            defaults.set(true, forKey: "where.askedAlways")
            manager.requestAlwaysAuthorization()
        case .denied, .restricted, .authorizedWhenInUse:
            openSettings()
        default:
            break
        }
        resume()
    }

    func stop() {
        telling = false
        defaults.set(false, forKey: "where.telling")
        manager.stopMonitoringSignificantLocationChanges()
        manager.stopMonitoringVisits()
        unheard = []
        tend()
    }

    func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // On opening the app: a fresh fix, if the last one is not recent.
    func freshen() {
        guard telling, !eyes, state == .always || state == .whileOpen else { return }
        tend()
        if let lastSent, Date().timeIntervalSince(lastSent) < 15 * 60 { return }
        manager.requestLocation()
    }

    private func resume() {
        tend()
        guard telling, !eyes, state == .always || state == .whileOpen else { return }
        manager.startMonitoringSignificantLocationChanges()
        // Visits come only with always; the phone says when he stays.
        if state == .always { manager.startMonitoringVisits() } else { manager.stopMonitoringVisits() }
    }

    private func read(_ status: CLAuthorizationStatus) {
        switch status {
        case .authorizedAlways: state = .always
        case .authorizedWhenInUse: state = .whileOpen
        case .denied, .restricted: state = .refused
        default: state = .unasked
        }
    }

    private func send(_ fix: CLLocation) async {
        await send { try await $0.location(fix) }
    }

    // A visit is told once it is known, and a crossing as it happens; one the
    // house missed waits for the next send, whatever it is, while the app lives.
    private func send(_ word: Unheard) async {
        guard telling else { return }
        unheard = Array((unheard + [word]).suffix(20))
        await send { _ in nil }
    }

    private func send(_ told: (HouseClient) async throws -> HouseClient.Heard?) async {
        guard !eyes, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let house = HouseClient(baseAddress: address)
        lastSent = Date()
        // A wake in the background has a few seconds; ask for them.
        let errand = Errand("where")
        defer { errand.end() }
        // A move that woke the app is a wake in the phone's word too, and the
        // word (with the wifi's name) goes first, so the house reads the fix
        // beside the network it came from.
        if UIApplication.shared.applicationState == .background {
            await PhoneWord.shared.say(.wake)?.value
        }
        var last: HouseClient.Heard?
        // Taken out before the first await, so two sends never tell one twice.
        var pending = unheard
        unheard = []
        flush: while let word = pending.first {
            do {
                switch word {
                case .visit(let visit): last = try await house.location(visit)
                case .crossing(let fix): last = try await house.location(fix)
                }
            } catch HouseError.refused {
                // A crossing the house will not take (a place it has since let
                // go) is let go too, or it would hold back all that follow.
                guard case .crossing = word else { break flush }
            } catch {
                break flush
            }
            pending.removeFirst()
        }
        // Stopped meanwhile: nothing is held.
        unheard = telling ? Array((pending + unheard).suffix(20)) : []
        if let reply = try? await told(house) { last = reply }
        guard let reply = last else { return }
        heard = Date()
        defaults.set(heard, forKey: "where.heard")
        if let named = reply.place {
            place = named
            defaults.set(named, forKey: "where.place")
        }
        // The house's list has changed since the phone read it.
        if reply.places != defaults.string(forKey: "where.placesTag") { await tend().value }
    }
}

// The places the house named, watched by iOS itself.
private extension Whereabouts {
    var watches: Bool { telling && !eyes && state == .always }

    // The ids of the places he is inside, so a report that only says again
    // what is held, or the first that he is outside, is not a crossing.
    var inside: Set<String> {
        get { Set(defaults.stringArray(forKey: "where.inside") ?? []) }
        set { defaults.set(newValue.sorted(), forKey: "where.inside") }
    }

    func count(_ places: Int) {
        watching = places
        defaults.set(places, forKey: "where.watching")
    }

    // The watched set made to agree with the house's list and with his
    // choice, one turn at a time; asked again while one waits, it is that one.
    @discardableResult
    func tend() -> Task<Void, Never> {
        if tendingWaits, let tending { return tending }
        let before = tending
        tendingWaits = true
        let next = Task {
            await before?.value
            tendingWaits = false
            await settle()
        }
        tending = next
        return next
    }

    func settle() async {
        guard !eyes else { return }
        guard watches else {
            // Not yet asked, or the phone has not said: nothing to undo.
            if telling, state == .unasked { return }
            return await forget()
        }
        if #available(iOS 18.0, *), session == nil { session = CLServiceSession(authorization: .always) }
        listen()
        let errand = Errand("where.places")
        defer { errand.end() }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty,
              let list = try? await HouseClient(baseAddress: address).places(), watches else { return }
        // iOS watches twenty for an app; the house names eighteen at most.
        let listed = Array(list.places.prefix(18))
        let monitor = await monitor.value
        var held: [WatchedPlace] = []
        for id in await monitor.identifiers {
            // One whose circle cannot be read matches nothing and is let go.
            held.append(await Self.circle(id, in: monitor) ?? WatchedPlace(id: id, lat: 0, lon: 0, r: 0))
        }
        let change = WatchedPlace.change(from: held, to: listed)
        count(listed.count)
        for id in change.remove { await monitor.remove(id) }
        inside.formIntersection(listed.map(\.id))
        for place in change.add {
            let circle = CLMonitor.CircularGeographicCondition(
                center: CLLocationCoordinate2D(latitude: place.lat, longitude: place.lon), radius: place.r)
            await monitor.add(circle, identifier: place.id, assuming: inside.contains(place.id) ? .satisfied : .unsatisfied)
        }
        defaults.set(list.tag, forKey: "where.placesTag")
    }

    // Every circle let go, and every word about them.
    func forget() async {
        if #available(iOS 18.0, *) { (session as? CLServiceSession)?.invalidate() }
        session = nil
        guard watching > 0 || defaults.string(forKey: "where.placesTag") != nil else { return }
        let monitor = await monitor.value
        for id in await monitor.identifiers { await monitor.remove(id) }
        count(0)
        defaults.removeObject(forKey: "where.placesTag")
        defaults.removeObject(forKey: "where.inside")
    }

    func listen() {
        guard listening == nil else { return }
        listening = Task {
            let monitor = await monitor.value
            do {
                for try await event in await monitor.events { await crossed(event, in: monitor) }
            } catch {}
            listening = nil
        }
    }

    func crossed(_ event: CLMonitor.Event, in monitor: CLMonitor) async {
        guard event.state == .satisfied || event.state == .unsatisfied,
              let place = await Self.circle(event.identifier, in: monitor), watches else { return }
        let entered = event.state == .satisfied
        guard Fix.crossed(satisfied: entered, inside: inside.contains(place.id)) else { return }
        if entered { inside.insert(place.id) } else { inside.remove(place.id) }
        let fix = Fix.crossing(of: place, entered: entered, at: event.date, last: manager.location)
        // Told beside the watching, so the next crossing is not kept waiting.
        Task { await send(.crossing(fix)) }
    }

    static func circle(_ id: String, in monitor: CLMonitor) async -> WatchedPlace? {
        guard let circle = await monitor.record(for: id)?.condition as? CLMonitor.CircularGeographicCondition else { return nil }
        return WatchedPlace(id: id, lat: circle.center.latitude, lon: circle.center.longitude, r: circle.radius)
    }
}

// A few seconds asked of the phone in the background, and given back when the
// work ends or the phone wants them, so what is held in memory is not lost to
// an app ended for overstaying.
@MainActor
private final class Errand {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(_ name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in self?.end() }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}

extension Whereabouts: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.read(status)
            self.resume()
            self.freshen()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else { return }
        Task { @MainActor in await self.send(fix) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
        Task { @MainActor in await self.send(.visit(visit)) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}

// The Settings sheet's section: what it does, in the house's words, and one
// thing to press for the state it is in.
struct WhereaboutsSection: View {
    @ObservedObject private var whereabouts = Whereabouts.shared

    var body: some View {
        SettingsRoom("Where you are", note: note) {
            // The place the house last named, its hour in gilt, as Home sets one.
            if whereabouts.telling, let heard = whereabouts.heard {
                HeardLine(words: Self.words(whereabouts.place), hour: Self.time(heard))
            }
            if let line {
                Text(line)
                    .font(.system(.body, design: .serif).italic())
                    .foregroundStyle(Theme.ink.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let watched {
                Text(watched)
                    .font(.system(.body, design: .serif).italic())
                    .foregroundStyle(Theme.ink.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            SettingsActions {
                ForEach(actions, id: \.title) { action in
                    SettingsAction(action.title, quiet: action.stop, run: action.run)
                }
            }
        }
    }

    private var line: String? {
        guard whereabouts.telling else { return nil }
        switch whereabouts.state {
        case .refused:
            return "Location is off for chintan in the phone's Settings."
        case .whileOpen:
            return "The house hears only while the app is open."
        case .always:
            return "The house hears a few times a day, and each place you stay."
        case .unasked:
            return nil
        }
    }

    private var watched: String? {
        guard whereabouts.telling, whereabouts.state == .always, whereabouts.watching > 0 else { return nil }
        let places = whereabouts.watching == 1 ? "1 place" : "\(whereabouts.watching) places"
        return "It is also watching \(places) the house named, and tells it as you come and go."
    }

    // The whole of it before he says yes; once on, only the promise.
    private var note: String {
        whereabouts.telling
            ? "Only the house hears it; the phone keeps nothing but the word."
            : "A few times a day the phone tells the house roughly where it is and the wifi it is on, so the day's line can say at home, at work or out; told always, each place you stay and for how long too. Only the house hears it; the phone keeps nothing but the word."
    }

    static func time(_ heard: Date) -> String {
        heard.formatted(Calendar.current.isDateInToday(heard) ? .dateTime.hour().minute() : .dateTime.weekday(.abbreviated).hour().minute())
    }

    // The house's word for the place, as the day's line would say it.
    static func words(_ place: String?) -> String {
        switch place {
        case "home": return "At home"
        case "work": return "At work"
        case "out": return "Out"
        case let other?: return other.prefix(1).uppercased() + other.dropFirst()
        case nil: return "Heard"
        }
    }

    private typealias Action = (title: String, stop: Bool, run: () -> Void)

    private var actions: [Action] {
        let begin: Action = ("Tell the house", false, whereabouts.tell)
        let stop: Action = ("Stop telling", true, whereabouts.stop)
        guard whereabouts.telling else { return [begin] }
        switch whereabouts.state {
        case .unasked: return [begin]
        case .whileOpen: return [("Tell it always", false, whereabouts.tell), stop]
        case .refused: return [("Open the phone's Settings", false, whereabouts.openSettings), stop]
        case .always: return [stop]
        }
    }
}

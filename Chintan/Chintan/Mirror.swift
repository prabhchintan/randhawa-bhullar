import SwiftUI
import UIKit

// The mirror: him, never the house (his word, 2026-11-20). The house reads
// what it already keeps and says it with him as the subject (GET /v1/mirror):
// one line for Home, the day's lesson and teacher, his own days. Its page
// left the phone with the shell of 2026-12-25; the store stays, for the Mac
// wall's line and for Home's old road while a house has no /v1/home yet.
extension HouseClient {
    struct Mirror: Codable, Equatable {
        struct Line: Codable, Equatable {
            let kind: String
            let kicker: String
            let text: String
            let more: String
            let id: String?
        }
        struct Yours: Codable, Equatable, Identifiable {
            let kind: String
            let id: String
            let text: String
        }
        struct Lesson: Codable, Equatable {
            let id: String
            let title: String
            let kind: String?
            let teller: String
            let source: String?
            let lesson: String
            let quote: String?
            let video: String?
            var mark: String?
        }
        struct Teacher: Codable, Equatable {
            let key: String
            let name: String
            let years: String?
            let occasion: String?
            let field: String?
            let idea: String
        }
        struct Day: Codable, Equatable, Identifiable {
            let key: String
            let title: String
            let said: String
            let series: [Double?]
            let unit: String?
            var id: String { key }
        }
        let day: String
        var line: Line?
        var yours: [Yours]?
        var lesson: Lesson?
        var teacher: Teacher?
        var days: [Day]?
    }

    func mirror() async throws -> Mirror {
        guard let url = houseURL("/v1/mirror") else { throw HouseError.noAddress }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw HouseError.unreachable }
        if http.statusCode == 404 { throw HouseError.noDoor }
        guard http.statusCode == 200 else { throw HouseError.unreachable }
        return try JSONDecoder().decode(Mirror.self, from: data)
    }

    // What he opened and for how long, a batch as the app leaves the front,
    // with whose taps they are (phone, mac), the build that noted them and
    // how the app came to the front. True only on the house's own yes.
    func taps(_ batch: [Taps.Tap], source: String?) async -> Bool {
        struct Batch: Encodable {
            let taps: [Taps.Tap]
            let device: String
            let build: String
            let source: String?
        }
        guard let url = houseURL("/v1/taps"),
              let body = try? JSONEncoder().encode(Batch(taps: batch, device: Taps.device, build: Taps.build, source: source))
        else { return false }
        return await send(url, body)
    }

    private func send(_ url: URL, _ body: Data) async -> Bool {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 12
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        guard let (_, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse else { return false }
        return (200..<300).contains(http.statusCode)
    }
}

// The mirror as last read, kept on the phone so its line opens lettered offline.
@MainActor final class MirrorStore: ObservableObject {
    static let shared = MirrorStore()

    @Published private(set) var mirror: HouseClient.Mirror?
    private var reading = false
    private var readAt = Date.distantPast

    private static let file = Kept.file("mirror.json")

    private init() {
        if let data = try? Data(contentsOf: Self.file),
           let kept = try? JSONDecoder().decode(HouseClient.Mirror.self, from: data) {
            mirror = kept
        }
    }

    var yours: [HouseClient.Mirror.Yours] { mirror?.yours ?? [] }

    // Read again when asked, never twice inside twenty seconds unless forced.
    func read(force: Bool = false) async {
        guard !reading, force || Date.now.timeIntervalSince(readAt) > 20 else { return }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else {
            return
        }
        reading = true
        defer { reading = false }
        do {
            let fresh = try await HouseClient(baseAddress: address).mirror()
            readAt = .now
            if fresh != mirror { withAnimation(.smooth) { mirror = fresh } }
            if let data = try? JSONEncoder().encode(fresh) { try? data.write(to: Self.file, options: .atomic) }
        } catch {
            // A quiet house leaves the mirror as it was kept.
        }
    }
}

// The tap ledger's hand on the phone: what he opened and for how long, noted
// as it happens and handed to the house as the app leaves the front. Use,
// never content; the house learns by watching, so nothing here asks him to
// rate a thing. Every tap is written to the phone's own disk as it is noted
// and leaves it only once the house has answered yes, so a visit read out
// of the house's reach, or cut short by the system, is still counted.
@MainActor final class Taps {
    static let shared = Taps()

    struct Tap: Codable {
        let at: String
        let what: String
        var id: String?
        var secs: Double?
        var device: String?
        var source: String?
    }

    // Whose taps these are: the phone's, or the Mac wall's.
    #if targetEnvironment(macCatalyst)
    nonisolated static let device = "mac"
    #else
    nonisolated static let device = "phone"
    #endif
    nonisolated static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""

    // How the app came to the front this visit: the icon unless a widget's
    // link brought it. Carried on the visit's own row and on the batch.
    var source = "icon"

    private var waiting: [Tap]
    private var began: [String: (Date, String?)] = [:]
    private var sending = false
    private static let file = Kept.file("taps.json")
    private static let stamp: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.timeZone = .current
        return f
    }()

    // The house's eyes and the walk leave no taps.
    private static let quiet = ProcessInfo.processInfo.arguments.contains("--house")
        || ProcessInfo.processInfo.arguments.contains("--self-walk")

    private init() {
        waiting = (try? Data(contentsOf: Self.file)).flatMap { try? JSONDecoder().decode([Tap].self, from: $0) } ?? []
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(waiting) else { return }
        try? data.write(to: Self.file, options: .atomic)
    }

    func note(_ what: String, id: String? = nil, secs: Double? = nil) {
        guard !Self.quiet else { return }
        waiting.append(Tap(at: Self.stamp.string(from: .now), what: what, id: id,
                           secs: secs.map { ($0 * 10).rounded() / 10 }, device: Self.device,
                           source: what == "app" ? source : nil))
        // Weeks out of reach still end somewhere; a batch on its way is left whole.
        if !sending, waiting.count > 2000 { waiting.removeFirst(waiting.count - 2000) }
        save()
    }

    // A thing with a length: begun here, noted with its seconds when it ends.
    func begin(_ what: String, id: String? = nil) {
        began[what] = (.now, id)
    }

    func end(_ what: String) {
        guard let (at, id) = began.removeValue(forKey: what) else { return }
        note(what, id: id, secs: Date.now.timeIntervalSince(at))
    }

    // Everything still open is closed, and the batch goes.
    func leave() {
        for what in Array(began.keys) { end(what) }
        send()
        source = "icon"
    }

    // What waits goes to the house, with a little of the system's patience
    // asked for so the send outlives the app's step back. What the house
    // did not take stays on disk for the next.
    func send() {
        guard !sending, !waiting.isEmpty, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let batch = waiting
        let came = source
        sending = true
        let pass = UIApplication.shared.beginBackgroundTask(withName: "taps", expirationHandler: nil)
        Task {
            if await HouseClient(baseAddress: address).taps(batch, source: came) {
                waiting.removeFirst(min(batch.count, waiting.count))
                save()
            }
            sending = false
            UIApplication.shared.endBackgroundTask(pass)
        }
    }
}

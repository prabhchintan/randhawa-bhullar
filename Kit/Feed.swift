import ImageIO
import SwiftUI
import UIKit

// The feed: the day's art, read from two static lists on one host and kept
// on the phone. The house publishes, the app reads. Nothing about the
// person or the phone is sent: every call is a plain GET of a static file,
// with no query, no body, no cookie and no identifier. This file is the
// only place in either app that touches the network (scripts/quiet.py).

// One work, as the museum's card names it.
struct Work: Codable, Identifiable, Equatable {
    let id: String
    let file: String
    var title: String?
    var artist: String?
    var year: String?
    var medium: String?
    var credit: String?
    var museum: String?
    var licence: String?
    var url: String?
    var ratio: Double?
    var subcontinent: Bool?
}

private struct WorksList: Codable {
    var v: Int?
    var updated: String?
    var works: [Work]
}

private struct DaysList: Codable {
    struct Day: Codable {
        var works: [String]
    }

    var v: Int?
    var updated: String?
    var days: [String: Day]
}

// The wire. One host, GET only, no redirect followed, no cookie kept, no
// cache, and the same two plain headers from every phone.
private enum Wire {
    static let host = "prabhchintan.com"
    static let works = "/feed/v1/works.json"
    static let days = "/feed/v1/days.json"

    private static let session: URLSession = {
        let plain = URLSessionConfiguration.ephemeral
        plain.httpCookieStorage = nil
        plain.httpShouldSetCookies = false
        plain.httpCookieAcceptPolicy = .never
        plain.urlCache = nil
        plain.urlCredentialStorage = nil
        plain.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        plain.timeoutIntervalForRequest = 20
        plain.timeoutIntervalForResource = 90
        plain.waitsForConnectivity = false
        // Low Data Mode is the person's word that the wire is dear: no art
        // is fetched while it is on.
        plain.allowsConstrainedNetworkAccess = false
        // The system would otherwise send the phone's languages and the
        // app's build. Every phone says the same two things instead.
        plain.httpAdditionalHeaders = ["Accept-Language": "en", "User-Agent": "art-feed/1"]
        return URLSession(configuration: plain, delegate: Stay(), delegateQueue: nil)
    }()

    // A path on the one host, or nothing. The host is never read from the
    // feed: a work's `file` can name a path and no more.
    static func address(_ path: String) -> URL? {
        guard path.hasPrefix("/"), !path.hasPrefix("//") else { return nil }
        for mark in ["?", "#", "@", "\\", ".."] where path.contains(mark) { return nil }
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = host
        parts.path = path
        guard let url = parts.url, url.host == host, url.query == nil, url.fragment == nil else { return nil }
        return url
    }

    // The file's bytes, or nil for any answer but a plain 200 within `most`.
    static func get(_ path: String, most: Int) async -> Data? {
        guard let url = address(path) else { return nil }
        var ask = URLRequest(url: url)
        ask.httpMethod = "GET"
        ask.httpShouldHandleCookies = false
        guard let (data, answer) = try? await session.data(for: ask),
              (answer as? HTTPURLResponse)?.statusCode == 200,
              !data.isEmpty, data.count <= most else { return nil }
        return data
    }

    // A redirect is never followed: the files live where the contract says.
    private final class Stay: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest,
                        completionHandler: @escaping (URLRequest?) -> Void) {
            completionHandler(nil)
        }
    }
}

// Where the kept copy lives: Application Support, out of backups, never
// Caches, so the system does not empty the wall on its own.
private enum Kept {
    static let folder: URL = {
        var url = (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                   ?? FileManager.default.temporaryDirectory).appendingPathComponent("Feed", isDirectory: true)
        try? FileManager.default.createDirectory(at: url.appendingPathComponent("pictures", isDirectory: true),
                                                 withIntermediateDirectories: true)
        // The feed can always be read again, so it stays out of backups.
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? url.setResourceValues(values)
        return url
    }()

    static let worksFile = folder.appendingPathComponent("works.json")
    static let daysFile = folder.appendingPathComponent("days.json")

    static func file(_ id: String) -> URL {
        folder.appendingPathComponent("pictures", isDirectory: true).appendingPathComponent(id + ".jpg")
    }

    static func has(_ id: String) -> Bool {
        safe(id) && FileManager.default.fileExists(atPath: file(id).path)
    }

    // An id becomes a file name, so it may hold letters, digits, dot, dash
    // and underscore, and nothing else.
    static func safe(_ id: String) -> Bool {
        !id.isEmpty && id.count <= 120 && !id.hasPrefix(".")
            && id.unicodeScalars.allSatisfy { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || "._-".unicodeScalars.contains($0)) }
    }

    // A kept picture decoded at once, no larger than the screen needs.
    static func quick(_ url: URL, side: CGFloat) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: side,
        ]
        guard let drawn = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: drawn)
    }

    // Whether bytes are a picture of a sane size, read from the header.
    static func isPicture(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let facts = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let wide = facts[kCGImagePropertyPixelWidth] as? Double,
              let tall = facts[kCGImagePropertyPixelHeight] as? Double else { return false }
        return wide >= 200 && tall >= 200 && wide <= 8000 && tall <= 8000
    }
}

// The gallery both apps hang from: the work on the wall, the day's shelf
// behind it, and the kept copy that makes the first frame a painting with
// no network at all. A failed fetch changes nothing on screen.
@MainActor
final class Feed: ObservableObject {
    static let shared = Feed()

    // The work on the wall and its picture, nil while the phone holds none.
    @Published private(set) var work: Work?
    @Published private(set) var image: UIImage?
    // The day's works the phone holds, the lead first.
    @Published private(set) var shelf: [Work] = []
    // Likes, by work id. A note on the phone; it never leaves it.
    @Published private(set) var likes: Set<String>
    // Counts up when the kept pictures change, so a view can read again.
    @Published private(set) var kept = 0

    private var works: [String: Work] = [:]
    private var days: [String: [String]] = [:]
    private var day = ""
    private var fetching = false

    private enum Keys {
        static let likes = "feed-likes"
        static let chosen = "feed-chosen"
        static let listed = "feed-listed"
        static let tries = "feed-tries"
        static let triedAt = "feed-triedAt"
    }

    // Days of leads kept behind today, and fetched ahead of it.
    private static let behind = 90
    private static let ahead = 7
    // Attempts in one day, and the least time between two.
    private static let attempts = 4
    private static let pause: TimeInterval = 900

    private init() {
        likes = Set(UserDefaults.standard.stringArray(forKey: Keys.likes) ?? [])
        readKept()
        // The first frame is the painting: the kept lists and the day's
        // picture are read here, before any view is drawn.
        day = Self.key(.now)
        shelf = daySet(day)
        if let first = chosen(in: shelf), let picture = Kept.quick(Kept.file(first.id), side: Self.side) {
            work = first
            image = picture
        }
    }

    // MARK: The day

    // Called when the app comes forward. A new day hangs its own work; the
    // lists are asked for at most once a day.
    func wake() async {
        let now = Self.key(.now)
        if now != day || work == nil {
            day = now
            shelf = daySet(now)
            if let first = chosen(in: shelf) {
                await show(first, animated: true)
            }
        }
        await fetchIfDue()
    }

    // One step along the day's shelf, round at either end. The choice holds
    // for the day. False when there is nowhere to turn.
    @discardableResult
    func turn(_ by: Int) async -> Bool {
        guard shelf.count > 1 else { return false }
        let at = shelf.firstIndex { $0.id == work?.id } ?? 0
        let next = shelf[((at + by) % shelf.count + shelf.count) % shelf.count]
        UserDefaults.standard.set(next.id + "|" + day, forKey: Keys.chosen)
        await show(next, animated: true)
        return true
    }

    func liked(_ work: Work) -> Bool { likes.contains(work.id) }

    // A like, or the same act again to take it back.
    func like(_ work: Work) {
        if likes.contains(work.id) { likes.remove(work.id) } else { likes.insert(work.id) }
        UserDefaults.standard.set(Array(likes).sorted(), forKey: Keys.likes)
    }

    // The work a day opens on, when the phone holds its picture: the one on
    // the wall for today, the day's lead otherwise.
    func lead(on date: Date) -> Work? {
        let key = Self.key(date)
        if key == day, let work, (days[key] ?? []).contains(work.id) { return work }
        return (days[key] ?? []).lazy.compactMap { self.works[$0] }.first { Kept.has($0.id) }
    }

    // A kept work's picture, decoded off the main thread at the screen's size.
    func picture(of work: Work) async -> UIImage? {
        if work.id == self.work?.id, let image { return image }
        let url = Kept.file(work.id)
        let side = Self.side
        return await Task.detached(priority: .userInitiated) { Kept.quick(url, side: side) }.value
    }

    // Where a kept work's file is, for a save to Photos.
    func fileURL(of work: Work) -> URL? {
        Kept.has(work.id) ? Kept.file(work.id) : nil
    }

    // MARK: The kept copy

    private func readKept() {
        if let data = try? Data(contentsOf: Kept.worksFile),
           let list = try? JSONDecoder().decode(WorksList.self, from: data) {
            works = Dictionary(list.works.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        }
        if let data = try? Data(contentsOf: Kept.daysFile),
           let list = try? JSONDecoder().decode(DaysList.self, from: data) {
            days = list.days.mapValues { $0.works }
        }
    }

    private func writeKept() {
        let list = WorksList(v: 1, updated: day, works: works.values.sorted { $0.id < $1.id })
        try? JSONEncoder().encode(list).write(to: Kept.worksFile, options: .atomic)
        let calendar = DaysList(v: 1, updated: day, days: days.mapValues { DaysList.Day(works: $0) })
        try? JSONEncoder().encode(calendar).write(to: Kept.daysFile, options: .atomic)
    }

    private static let dayFormat: DateFormatter = {
        let format = DateFormatter()
        format.calendar = Calendar(identifier: .gregorian)
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        return format
    }()

    private static func key(_ date: Date) -> String { dayFormat.string(from: date) }

    private static func key(_ date: Date, plus count: Int) -> String {
        key(Calendar.current.date(byAdding: .day, value: count, to: date) ?? date)
    }

    // The works of a day whose pictures the phone holds, liked ones first.
    // A day the lists do not reach falls back to the latest day before it
    // that the phone still holds, so the wall is never bare for want of a
    // fetch.
    private func daySet(_ key: String) -> [Work] {
        func held(_ day: String) -> [Work] {
            (days[day] ?? []).compactMap { works[$0] }.filter { Kept.has($0.id) }
        }
        var found = held(key)
        if found.isEmpty {
            for earlier in days.keys.filter({ $0 < key }).sorted(by: >) {
                found = held(earlier)
                if !found.isEmpty { break }
            }
        }
        return found.filter { likes.contains($0.id) } + found.filter { !likes.contains($0.id) }
    }

    // The work the day opens on: the one turned to today, else the lead.
    private func chosen(in list: [Work]) -> Work? {
        if let saved = UserDefaults.standard.string(forKey: Keys.chosen) {
            let parts = saved.split(separator: "|", maxSplits: 1).map(String.init)
            if parts.count == 2, parts[1] == day, let match = list.first(where: { $0.id == parts[0] }) {
                return match
            }
        }
        return list.first
    }

    private func show(_ next: Work, animated: Bool) async {
        if next.id == work?.id, image != nil { return }
        let url = Kept.file(next.id)
        let side = Self.side
        let picture = await Task.detached(priority: .userInitiated) { Kept.quick(url, side: side) }.value
        guard let picture else { return }
        work = next
        if animated, image != nil {
            withAnimation(.easeInOut(duration: 0.6)) { image = picture }
        } else {
            image = picture
        }
    }

    private static var side: CGFloat {
        let screen = UIScreen.main
        return Swift.max(screen.bounds.width, screen.bounds.height) * screen.scale
    }

    // MARK: The fetch

    // The pictures a day wants on the phone: its own shelf, and the lead of
    // each of the days just ahead, so a week without the wire still opens
    // on a painting.
    private func wanted() -> [String] {
        var ids = days[day] ?? []
        for step in 1...Self.ahead {
            if let lead = days[Self.key(.now, plus: step)]?.first { ids.append(lead) }
        }
        return ids.filter { Kept.safe($0) && works[$0] != nil }
    }

    private func missing() -> [String] {
        wanted().filter { !Kept.has($0) }
    }

    // The lists once a day, then whatever pictures are still owed. A day
    // tries a few times at most, well apart, and says nothing when it fails.
    private func fetchIfDue() async {
        guard !fetching else { return }
        let defaults = UserDefaults.standard
        let listed = defaults.string(forKey: Keys.listed) == day
        if listed, missing().isEmpty { return }
        let parts = (defaults.string(forKey: Keys.tries) ?? "").split(separator: "|").map(String.init)
        let tried = parts.count == 2 && parts[0] == day ? Int(parts[1]) ?? 0 : 0
        let last = defaults.object(forKey: Keys.triedAt) as? Date ?? .distantPast
        guard tried < Self.attempts, abs(Date.now.timeIntervalSince(last)) > Self.pause else { return }
        fetching = true
        defer { fetching = false }
        defaults.set("\(day)|\(tried + 1)", forKey: Keys.tries)
        defaults.set(Date.now, forKey: Keys.triedAt)

        if !listed {
            guard let a = await Wire.get(Wire.works, most: 4_000_000),
                  let b = await Wire.get(Wire.days, most: 4_000_000),
                  let fresh = try? JSONDecoder().decode(WorksList.self, from: a),
                  let calendar = try? JSONDecoder().decode(DaysList.self, from: b),
                  !fresh.works.isEmpty else { return }
            merge(fresh, calendar)
            defaults.set(day, forKey: Keys.listed)
        }
        for id in missing() {
            guard let owed = works[id],
                  let data = await Wire.get(owed.file, most: 8_000_000),
                  Kept.isPicture(data) else { continue }
            try? data.write(to: Kept.file(id), options: .atomic)
            // The lead comes down first and is hung at once; the rest of
            // the day's works follow behind it.
            if work == nil {
                shelf = daySet(day)
                if let first = chosen(in: shelf) { await show(first, animated: true) }
            }
        }
        prune()
        kept += 1

        // The day's shelf may have arrived, or grown.
        let now = daySet(day)
        if now.map(\.id) != shelf.map(\.id) { shelf = now }
        let today = days[day] ?? []
        if work == nil || !today.contains(work?.id ?? ""), let first = chosen(in: now) {
            await show(first, animated: true)
        }
    }

    // The fresh lists laid over the kept ones. A published day is never
    // reshuffled, so the fresh word wins; days long gone are let go, and a
    // work no kept day or like names goes with them.
    private func merge(_ fresh: WorksList, _ calendar: DaysList) {
        for (key, value) in calendar.days where key.count == 10 {
            days[key] = value.works
        }
        let floor = Self.key(.now, plus: -Self.behind)
        days = days.filter { $0.key >= floor }
        var named = likes
        for ids in days.values { named.formUnion(ids) }
        var next: [String: Work] = [:]
        for (id, old) in works where named.contains(id) { next[id] = old }
        for item in fresh.works where Kept.safe(item.id) { next[item.id] = item }
        works = next
        writeKept()
    }

    // What stays on the phone: the day's shelf and the leads ahead, the lead
    // of each day behind, every liked work, and the work on the wall.
    private func prune() {
        var keep = Set(wanted()).union(likes).union(shelf.map(\.id))
        if let work { keep.insert(work.id) }
        let last = Self.key(.now, plus: Self.ahead)
        for (key, ids) in days where key <= last {
            if let lead = ids.first { keep.insert(lead) }
        }
        let pictures = Kept.folder.appendingPathComponent("pictures", isDirectory: true)
        for name in (try? FileManager.default.contentsOfDirectory(atPath: pictures.path)) ?? [] {
            let id = name.hasSuffix(".jpg") ? String(name.dropLast(4)) : name
            if !keep.contains(id) {
                try? FileManager.default.removeItem(at: pictures.appendingPathComponent(name))
            }
        }
    }
}

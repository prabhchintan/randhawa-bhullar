import SwiftUI

// Home in one answer (GET /v1/home, the shell of 2026-12-25). The house
// composes the words; the phone only sets them: the day, the line whole,
// up to three word rows (the letter, the visitors, one named thing for
// today), and the lead painting's record. A row is absent when it has
// nothing true to say; the line and the painting may be absent too, and
// then the phone sets what it kept.
struct HomeBody: Codable, Equatable {
    // The day's one line. `ref` is the line as the mirror's door gave it:
    // what the phone needs to open it whole (`more`) and to mark it (`kind`
    // and `id`), unchanged.
    struct Line: Codable, Equatable {
        struct Ref: Codable, Equatable {
            var kind: String?
            var more: String?
            var id: String?
        }
        var kicker: String
        // The kicker in fewer words, when the house sends one; Home falls
        // back on it when the whole does not fit its one line.
        var kickerShort: String?
        var text: String
        var kind: String
        var ref: Ref

        private enum CodingKeys: String, CodingKey {
            case kicker, text, kind, ref
            case kickerShort = "kicker_short"
        }

        init(kicker: String, text: String, kind: String, more: String?, id: String?) {
            (self.kicker, self.text, self.kind) = (kicker, text, kind)
            ref = Ref(kind: kind, more: more, id: id)
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            kicker = (try? c.decode(String.self, forKey: .kicker)) ?? ""
            kickerShort = try? c.decode(String.self, forKey: .kickerShort)
            text = try c.decode(String.self, forKey: .text)
            kind = (try? c.decode(String.self, forKey: .kind)) ?? "word"
            ref = (try? c.decode(Ref.self, forKey: .ref)) ?? Ref(kind: nil, more: nil, id: try? c.decode(String.self, forKey: .ref))
        }

        // The line opened whole, and its name on the marks ledger, as Home
        // has always sent it: the kind, a colon, the line's own id.
        var more: String { ref.more ?? text }
        var thing: String { "\(ref.kind ?? kind):\(ref.id ?? "")" }
    }

    struct Row: Codable, Equatable, Identifiable {
        var key: String
        var label: String
        var title: String
        var sub: String?
        var issue: Int?
        var date: String?
        var newest: Int?
        var count: Int?
        var kind: String?
        var url: String?
        // A due thing's own line off the board, whole, so the row opens it
        // with its reasons and Done.
        var row: String?

        var id: String { key }

        // A thing past its day: the row's own date when the house sends one
        // (GET /v1/home, a due row's `date`), else the "since" its sub begins with.
        var late: Bool {
            guard key == "today", kind == "due" else { return false }
            if let date { return date < HomeStore.dayFormat.string(from: .now) }
            return sub?.lowercased().hasPrefix("since ") ?? false
        }
    }

    // The house's week in two fractions, the whole and the top model, and
    // when it turns over, in words ("Wed 9 PM"): the two small rings at
    // Home's foot (Prab, 2026-12-30: "kinda miss having an eye on it").
    struct Meters: Codable, Equatable {
        var week: Double?
        var top: Double?
        var resets: String?
    }

    var date: String?
    var dateWords: String?
    var line: Line?
    var rows: [Row]
    var painting: HouseClient.Painting?
    var meters: Meters?

    private enum Keys: String, CodingKey {
        case date, line, rows, painting, meters
        case dateWords = "date_words"
    }

    init(date: String?, dateWords: String?, line: Line?, rows: [Row], painting: HouseClient.Painting? = nil) {
        (self.date, self.dateWords, self.line, self.rows, self.painting) = (date, dateWords, line, rows, painting)
    }

    // Lenient: whatever part of the answer reads is set; a row or a line
    // the phone cannot read is left out, never the whole of Home.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        date = try? c.decode(String.self, forKey: .date)
        dateWords = try? c.decode(String.self, forKey: .dateWords)
        line = try? c.decode(Line.self, forKey: .line)
        painting = try? c.decode(HouseClient.Painting.self, forKey: .painting)
        meters = try? c.decode(Meters.self, forKey: .meters)
        rows = ((try? c.decode([Maybe].self, forKey: .rows)) ?? []).compactMap(\.row)
    }

    private struct Maybe: Decodable {
        let row: Row?
        init(from decoder: Decoder) throws { row = try? Row(from: decoder) }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Keys.self)
        try c.encodeIfPresent(date, forKey: .date)
        try c.encodeIfPresent(dateWords, forKey: .dateWords)
        try c.encodeIfPresent(line, forKey: .line)
        try c.encode(rows, forKey: .rows)
        try c.encodeIfPresent(painting, forKey: .painting)
        try c.encodeIfPresent(meters, forKey: .meters)
    }
}

// Home's words as last read, kept on the phone (Application Support) and
// set on the very first frame, before the house is asked anything. One call
// a read; a house that has nothing newer answers in a few bytes. Out of the
// house's reach the kept words stay on the wall, and Home says quietly which
// day they are from once that day has passed. Never a spinner, never a word
// about the wire.
@MainActor final class HomeStore: ObservableObject {
    static let shared = HomeStore()

    @Published private(set) var body: HomeBody?
    // Whether the last read reached the house.
    @Published private(set) var reached = true
    private(set) var readAt = Date.distantPast
    private var reading = false
    private var etag: String?

    private static let file = Kept.file("home.json")
    private static let etagKey = "home.etag"

    private init() {
        guard let data = try? Data(contentsOf: Self.file),
              let kept = try? JSONDecoder().decode(HomeBody.self, from: data) else { return }
        body = kept
        etag = UserDefaults.standard.string(forKey: Self.etagKey)
    }

    nonisolated static let dayFormat: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    // The phone's own day. `--today YYYY-MM-DD` is the house's eyes' own, so
    // a plate of a kept day reads the same whenever it is taken.
    static var today: String {
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--today"), i + 1 < args.count { return args[i + 1] }
        return dayFormat.string(from: .now)
    }

    // The kept words are from a day gone by and the house did not answer.
    var stale: Bool {
        guard !reached, let day = body?.date else { return false }
        return day < Self.today
    }

    func read() async {
        guard !reading, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        reading = true
        defer { reading = false; readAt = .now }
        let house = HouseClient(baseAddress: address)
        var heard = false
        do {
            switch try await house.home(etag: body == nil ? nil : etag) {
            case .same:
                heard = true
            case .fresh(let data, let tag):
                if let fresh = try? JSONDecoder().decode(HomeBody.self, from: data) {
                    take(fresh, data: data, tag: tag)
                    heard = true
                }
            case .noDoor:
                heard = await old(house)
            }
        } catch {
            heard = false
        }
        if heard != reached { withAnimation(.smooth) { reached = heard } }
        guard heard else { return }
        await Road.freshen(house)
        // The letter comes down with its pictures when the house names an
        // issue the phone does not hold yet, so it opens at once, anywhere.
        let named = body?.rows.first { $0.key == "letter" }?.issue ?? 0
        if named > (LetterStore.shared.issue?.issue ?? 0) || LetterStore.shared.issue == nil {
            await LetterStore.shared.read()
        }
    }

    // What the fresh answer left unsaid (a reader that failed at the house)
    // stays as the phone kept it.
    private func take(_ fresh: HomeBody, data: Data?, tag: String?) {
        var whole = fresh
        if whole.line == nil { whole.line = body?.line }
        if whole.painting == nil { whole.painting = body?.painting }
        if whole != body { withAnimation(.smooth) { body = whole } }
        etag = tag
        UserDefaults.standard.set(tag, forKey: Self.etagKey)
        // The same bytes the house sent, unless the phone filled a gap.
        var bytes = whole == fresh ? data : nil
        if bytes == nil { bytes = try? JSONEncoder().encode(whole) }
        if let bytes { Kept.write(bytes, to: Self.file) }
    }

    // A house without /v1/home yet: the same Home from the doors it has
    // (the mirror's line, the letter, the book, the board's first thing for
    // today), so the app never shows less than it did. This road closes
    // when the house serves the one answer. False when none of them answered.
    private func old(_ house: HouseClient) async -> Bool {
        async let people = try? house.visitors()
        async let board = try? house.board()
        async let short = try? house.titles()
        await MirrorStore.shared.read(force: true)
        await LetterStore.shared.read()
        let (v, b, s) = await (people, board, short)
        guard v != nil || b != nil else { return false }

        var rows: [HomeBody.Row] = []
        if let issue = LetterStore.shared.issue {
            rows.append(.init(key: "letter", label: "LETTER", title: "No. \(issue.issue)", sub: issue.subject,
                              issue: issue.issue, date: issue.date))
        }
        if let v {
            GuestBook.keep(v)
            rows.append(Self.visitors(v))
        }
        if let b, let thing = BoardItem.today(BoardParser.parse(b)).first {
            let cut = s?[thing.line] ?? thing.short
            rows.append(.init(key: "today", label: "TODAY", title: cut.title, sub: thing.since ?? cut.hour, date: thing.date, kind: "due"))
        }
        let line = MirrorStore.shared.mirror?.line.map {
            HomeBody.Line(kicker: $0.kicker.uppercased(), text: $0.text, kind: $0.kind, more: $0.more, id: $0.id)
        }
        let fresh = HomeBody(date: Self.dayFormat.string(from: .now),
                             dateWords: Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                             line: line, rows: rows)
        take(fresh, data: nil, tag: nil)
        return true
    }

    // The book in a row's words: how many came this week and from where, or
    // plainly that nobody did.
    private static func visitors(_ people: [HouseClient.Visitor]) -> HomeBody.Row {
        let now = Int(Date.now.timeIntervalSince1970)
        let week = people.filter { now - $0.last < 7 * 86400 }.sorted { $0.last > $1.last }
        guard let newest = week.first else {
            return .init(key: "visitors", label: "VISITORS", title: "Nobody new this week", count: 0)
        }
        let title = week.count == 1 ? "One this week" : "\(week.count) this week"
        let places = week.prefix(2).map(\.placeSaid).joined(separator: " \u{00B7} ")
        return .init(key: "visitors", label: "VISITORS", title: title, sub: places, newest: newest.last, count: week.count)
    }
}

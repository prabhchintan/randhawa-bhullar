import Foundation

// The board's own shape, kept after the Board page left the phone (2026-12-25):
// the Mac wall letters the week from it, and Home's old road reads today's
// first thing from it while a house has no /v1/home yet.
struct BoardItem: Identifiable {
    // Fresh on each parse.
    var id = UUID()
    let text: String
    let date: String?
    let done: Bool
    // The line after its checkbox, as the house printed it; what done sends.
    var line: String = ""
}

struct BoardSection: Identifiable {
    let id = UUID()
    let title: String
    let items: [BoardItem]
    // A shelf named by its day (Today, Tomorrow, Friday): the name is the date.
    var named = false
}

extension BoardSection {
    // The open things by when they fall, soonest first: Today (and anything
    // already past), then each day left in the week (through Sunday) on a
    // shelf of its own, Tomorrow and then the weekday by name, and Later for
    // the rest combined. Never fewer than the next three days named, so a
    // Saturday still sees Monday and Tuesday coming. Things without a date
    // close Later in the house's own order. Done means gone.
    static func shelves(_ sections: [BoardSection], without gone: Set<String>) -> [BoardSection] {
        var cal = Calendar.current
        cal.firstWeekday = 2
        let today = cal.startOfDay(for: .now)
        // The week ends on Sunday, or three days on when that comes first.
        let sunday = cal.dateInterval(of: .weekOfYear, for: today)?.end
            ?? cal.date(byAdding: .day, value: 7, to: today) ?? today
        let week = max(sunday, cal.date(byAdding: .day, value: 4, to: today) ?? sunday)
        let open = sections.flatMap(\.items).filter { !$0.done && !gone.contains($0.line) }
        let dated = open.filter { $0.day != nil }.sorted { $0.day! < $1.day! }
        let undated = open.filter { $0.day == nil }
        var shelves = [BoardSection(title: "Today", items: dated.filter { $0.day! <= today }, named: true)]
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today) ?? today
        var day = tomorrow
        while day < week {
            let items = dated.filter { cal.isDate($0.day!, inSameDayAs: day) }
            let title = day == tomorrow ? "Tomorrow" : day.formatted(.dateTime.weekday(.wide))
            shelves.append(BoardSection(title: title, items: items, named: true))
            day = cal.date(byAdding: .day, value: 1, to: day) ?? week
        }
        shelves.append(BoardSection(title: "Later", items: dated.filter { $0.day! >= week } + undated))
        return shelves.filter { !$0.items.isEmpty }
    }
}

// The house prints the board as plain text: a heading in capitals, then
// one task per line in the vault's own task shape, a date after the
// calendar mark and an optional phone lead after the bell. Anything the
// parser does not know is kept as a plain line.
enum BoardParser {
    static func parse(_ text: String) -> [BoardSection] {
        var sections: [BoardSection] = []
        var title = "The board"
        var items: [BoardItem] = []
        func flush() {
            if !items.isEmpty {
                sections.append(BoardSection(title: title, items: items))
            }
            items = []
        }
        for raw in text.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            if line.hasPrefix("- [") {
                let done = line.hasPrefix("- [x]") || line.hasPrefix("- [X]")
                let whole = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                var body = whole
                var date: String?
                if let mark = body.range(of: "📅") {
                    let tail = body[mark.upperBound...].trimmingCharacters(in: .whitespaces)
                    date = tail.components(separatedBy: " ").first
                    body = String(body[..<mark.lowerBound]).trimmingCharacters(in: .whitespaces)
                }
                items.append(BoardItem(text: body, date: date, done: done, line: whole))
            } else if !line.hasPrefix("-"), line == line.uppercased(), line.count < 40 {
                flush()
                title = line.capitalized
            } else {
                items.append(BoardItem(text: line, date: nil, done: false))
            }
        }
        flush()
        return sections
    }
}


extension BoardItem {
    private static let dayFormat: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    var day: Date? { date.flatMap { Self.dayFormat.date(from: $0) } }

    // The thing itself, before its reasons.
    var gist: String {
        var cut = text
        for mark in [" (", "; ", ": ", ", "] {
            if let r = cut.range(of: mark) { cut = String(cut[..<r.lowerBound]) }
        }
        return cut
    }

    // Home is today (Prab, 2026-09-23 20:05): the open things due today and
    // any already past, the oldest first. The week and later are the Board's.
    static func today(_ sections: [BoardSection]) -> [BoardItem] {
        let end = Calendar.current.startOfDay(for: .now)
        return sections.flatMap(\.items)
            .filter { !$0.done && ($0.day.map { $0 <= end } ?? false) }
            .sorted { $0.day! < $1.day! }
    }

    // A thing in the fewest words that carry the most, and its hour apart.
    struct Short: Decodable, Equatable {
        let title: String
        let hour: String?
    }

    // A deed as the word that follows the thing ("Dentist call"); an empty
    // one goes, the thing alone says it ("Haircut" for "Book a haircut").
    private static let deeds: [String: String] = [
        "call": "call", "email": "email", "text": "text", "check": "check", "order": "order",
        "return": "return", "renew": "renewal", "pay": "payment", "book": "", "schedule": "",
        "send": "", "submit": "", "file": "", "confirm": "", "ask": "", "cancel": "", "get": "", "do": ""]

    // Where the reasons begin: the thing is said before them.
    private static let reasons: Set<String> = ["about", "for", "re", "regarding", "with", "before", "by",
                                               "until", "from", "so", "because", "after", "via", "and"]

    // The day and the hour are said apart, never in the title.
    private static let times: Set<String> = [
        "today", "tomorrow", "tonight", "morning", "afternoon", "evening", "noon", "this", "next",
        "am", "pm", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
        "mon", "tue", "wed", "thu", "fri", "sat", "sun"]

    private static let hourWords = ["morning", "afternoon", "evening", "tonight", "noon"]

    // The house's line cut on the phone when the house is away, the way the
    // house cuts it: the noun of the thing in one to four words, the deed
    // after it only when the noun alone says nothing ("Dentist call", "UPS
    // pickup", "Water bill payment"), and the hour apart, a clock time the house
    // wrote ("8:30 AM", "before 5 PM") or a word ("evening").
    var short: Short {
        let hour: String? = {
            if let clock = text.firstMatch(of: /(?:(?:before|by|until) )?\d{1,2}(?::\d{2})? ?[AP]M\b/) {
                return String(clock.output)
            }
            let said = gist.lowercased().split(separator: " ").map(String.init)
            return Self.hourWords.first(where: said.contains)
        }()

        var words = gist.split(separator: " ").map { $0.trimmingCharacters(in: .punctuationCharacters) }
        // The thing is said before its reasons and before its hour.
        let clock = words.indices.first { i in
            words[i].firstMatch(of: /^\d{1,2}(:\d{2}|:\d{2}[ap]m|[ap]m)$/.ignoresCase()) != nil
                || (Int(words[i]) != nil && i + 1 < words.count && ["am", "pm"].contains(words[i + 1].lowercased()))
        }
        let reason = words.firstIndex { Self.reasons.contains($0.lowercased()) }
        if let stop = [clock, reason].compactMap({ $0 }).min(), stop > 0 {
            words = Array(words[..<stop])
        }
        words = words.filter { w in
            let l = w.lowercased()
            return !w.isEmpty && !["the", "a", "an", "his", "my"].contains(l) && !Self.times.contains(l)
        }
        var deed = ""
        if let first = words.first?.lowercased(), let noun = Self.deeds[first], words.count > 1 {
            deed = noun
            words.removeFirst()
        }
        // "Pickup at the UPS store": the place's own short name leads the thing.
        var place: [String] = []
        if let at = words.firstIndex(where: { $0.lowercased() == "at" }) {
            place = Array(words[(at + 1)...])
            words = Array(words[..<at])
        }
        // "Lesson 3 of 3" is the count, for the plaque.
        if words.count > 3, Int(words[words.count - 3]) != nil, words[words.count - 2] == "of",
           Int(words[words.count - 1]) != nil {
            words.removeLast(3)
        }
        // "Photos into the shared album": the thing is after its last small word.
        if let small = words.lastIndex(where: { ["to", "of", "on", "in", "into"].contains($0.lowercased()) }),
           small < words.count - 1 {
            words = Array(words[(small + 1)...])
        }
        if let initials = place.last(where: { $0.count > 1 && $0 == $0.uppercased() && $0.allSatisfy(\.isLetter) }),
           !words.contains(initials), let noun = words.last {
            words = [initials, noun]
        } else if words.count > 3 {
            // "Front porch light bulb": the last two carry it.
            words = Array(words.suffix(2))
        }
        if !deed.isEmpty { words.append(deed) }
        var title = words.isEmpty ? gist : words.joined(separator: " ")
        title = title.prefix(1).uppercased() + title.dropFirst()
        return Short(title: title, hour: hour)
    }

    // An invented day for the eyes, its things the shape of real ones.
    static var stagedDay: [BoardItem] {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        let today = f.string(from: .now)
        let past = f.string(from: Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now)
        return [
            BoardItem(text: "Pay the water bill (due two days ago; a late fee after Friday)", date: past, done: false),
            BoardItem(text: "Call the dentist before 5 PM about moving the cleaning", date: today, done: false),
            BoardItem(text: "Return the library books this evening (three, the branch closes at 8)", date: today, done: false),
        ]
    }

    // The rest of an invented week for the wall's column: the days after
    // today, each the shape of a real thing.
    static var stagedWeek: [BoardItem] {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        func on(_ days: Int) -> String {
            f.string(from: Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now)
        }
        return [
            BoardItem(text: "Order the printer ink (the last cartridge is low)", date: on(1), done: false),
            BoardItem(text: "Renew the passport before the trip in November", date: on(2), done: false),
            BoardItem(text: "Send the photos to the shared album", date: on(2), done: false),
        ]
    }

    // A thing whose day has passed says when it fell.
    var since: String? {
        guard let day, day < Calendar.current.startOfDay(for: .now) else { return nil }
        let days = Calendar.current.dateComponents([.day], from: day, to: .now).day ?? 0
        return "since " + (days < 7 ? day.formatted(.dateTime.weekday(.abbreviated))
                                    : day.formatted(.dateTime.month(.abbreviated).day()))
    }
}

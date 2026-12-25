import SwiftUI

// The guest book: the site's visitors as people, the way a museum keeps a
// book by the door. The house folds Pulse's sessions into people (bots and
// datacenters left out); a person is one leaf and opens to their visits,
// each page and the time spent on it. A sheet over the painting, on glass,
// plaques for the text; the person's page turns inside the same sheet, on
// the same glass.
// (Prab, 2026-09-23 07:15: "a running list of actual humans who visited,
// where from, and if I want I can click on it and it shows me details".)
// When he last opened the book is kept, so who came since wears a gilt
// point; and the book itself as last read, so it opens full at once.
enum GuestBook {
    private static let key = "visitors.looked"
    private static let file = Kept.file("visitors.json")
    private static let pages = Kept.folder("visitors")

    static var looked: Int {
        get { UserDefaults.standard.integer(forKey: key) }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    // For the house's eyes: `--open book` reads the book as if last opened
    // a month ago, and keeps nothing.
    static var monthAgo: Int { Int(Date.now.timeIntervalSince1970) - 31 * 86400 }

    static func kept() -> [HouseClient.Visitor] {
        (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode([HouseClient.Visitor].self, from: $0) } ?? []
    }

    static func keep(_ people: [HouseClient.Visitor]) {
        if let data = try? JSONEncoder().encode(people) { Kept.write(data, to: file) }
    }

    // One person's visits as last read, so their page opens out of reach too.
    static func kept(person id: String) -> HouseClient.Visitor? {
        (try? Data(contentsOf: pages.appendingPathComponent(name(id))))
            .flatMap { try? JSONDecoder().decode(HouseClient.Visitor.self, from: $0) }
    }

    static func keep(person: HouseClient.Visitor) {
        if let data = try? JSONEncoder().encode(person) {
            Kept.write(data, to: pages.appendingPathComponent(name(person.id)))
        }
    }

    private static func name(_ id: String) -> String {
        id.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? String($0) : "-" }.joined() + ".json"
    }
}

struct VisitorsView: View {
    // The last look before this one: who came since wears a gilt point.
    var since = GuestBook.looked
    // For the house's eyes: opened on the person who read the most pages.
    var openBusiest = false

    @State private var people: [HouseClient.Visitor] = GuestBook.kept()
    // Home's own words, for the headline when nobody is new.
    @ObservedObject private var home = HomeStore.shared
    // That look as it stood when the book opened: reading the book sets a
    // new one, and the points must not be rubbed out under his eyes.
    @State private var before: Int?
    // The person whose page is turned to.
    @State private var person: HouseClient.Visitor?
    @State private var loaded = false
    @State private var away = false

    private struct Shelf: Identifiable {
        let title: String
        let rows: [HouseClient.Visitor]
        var id: String { title }
    }

    // By when they last came, and on each shelf whoever read most first.
    private var shelves: [Shelf] {
        let now = Date.now.timeIntervalSince1970
        func most(_ rows: [HouseClient.Visitor]) -> [HouseClient.Visitor] {
            rows.sorted { ($0.pages, $0.seconds, $0.last) > ($1.pages, $1.seconds, $1.last) }
        }
        let week = people.filter { now - Double($0.last) < 7 * 86400 }
        let month = people.filter { now - Double($0.last) >= 7 * 86400 && now - Double($0.last) < 31 * 86400 }
        let earlier = people.filter { now - Double($0.last) >= 31 * 86400 }
        return [Shelf(title: "This week", rows: most(week)), Shelf(title: "This month", rows: most(month)),
                Shelf(title: "Earlier", rows: most(earlier))]
            .filter { !$0.rows.isEmpty }
    }

    var body: some View {
        ZStack {
            if let person {
                PersonPage(person: person) { withAnimation(.snappy) { self.person = nil } }
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                book
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .task { await refresh() }
    }

    private var book: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                heading
                    .padding(.horizontal, 6)
                    .padding(.top, 30)
                ForEach(shelves) { shelf in
                    Text(shelf.title)
                        .font(Theme.label())
                        .tracking(1)
                        .foregroundStyle(Theme.gilt)
                        .padding(.horizontal, 6)
                        .padding(.top, 12)
                    ForEach(shelf.rows) { one in
                        VisitorLeaf(person: one, new: (before ?? since) > 0 && one.last > (before ?? since))
                            .onTapGesture {
                                Taps.shared.note("book.person")
                                withAnimation(.snappy) { person = one }
                            }
                            .accessibilityAddTraits(.isButton)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("The guest book")
                .font(Theme.label())
                .tracking(0.8)
                .foregroundStyle(Theme.ink.opacity(0.7))
            Text(summary)
                .font(.system(.title2, design: .serif).weight(.medium))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("book headline")
        }
    }

    // The book's headline. With nobody new it is Home's own sentence
    // ("Nobody new since Monday"), one voice in both places, and the people
    // who came before still stand beneath it; else how many came this month.
    private var summary: String {
        if let row = home.body?.rows.first(where: { $0.key == "visitors" }),
           row.count == 0, !row.title.isEmpty {
            return row.title.plainDashes + "."
        }
        if !people.isEmpty {
            let now = Date.now.timeIntervalSince1970
            let month = people.filter { now - Double($0.last) < 31 * 86400 }.count
            switch month {
            case 0: return "Nobody this month."
            case 1: return "One person this month."
            default: return "\(Self.spelled(month)) people this month."
            }
        }
        if !loaded { return "The guest book." }
        return away ? "The book is out of reach." : "Nobody has come by yet."
    }

    private static func spelled(_ n: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .spellOut
        let s = f.string(from: n as NSNumber) ?? "\(n)"
        return s.prefix(1).uppercased() + s.dropFirst()
    }

    private func refresh() async {
        if before == nil { before = since }
        defer { loaded = true }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else {
            away = true
            return
        }
        do {
            let fresh = try await HouseClient(baseAddress: address).visitors()
            people = fresh
            away = false
            GuestBook.keep(fresh)
            GuestBook.looked = Int(Date.now.timeIntervalSince1970)
        } catch {
            // The book as kept stays open; only an empty one says it is out of reach.
            away = true
        }
        if openBusiest, person == nil, let busiest = people.max(by: { $0.pages < $1.pages }) { person = busiest }
    }
}

// One person on the wall: where from, how much they read, and when they
// were last here, all in the one serif. Someone who only glanced in is
// lettered a shade quieter than someone who read.
private struct VisitorLeaf: View {
    let person: HouseClient.Visitor
    // Come since the last look.
    var new = false

    private var glance: Bool { person.pages <= 1 && person.seconds < 15 }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(person.placeSaid)
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(Theme.ink.opacity(glance ? 0.7 : 1))
                        // The point hangs in the margin, so the lines stay flush.
                        .overlay(alignment: .leading) {
                            if new {
                                NewPoint(color: Theme.gilt)
                                    .offset(x: -12)
                            }
                        }
                    if person.returning {
                        Text("returning")
                            .font(Theme.label(.caption2))
                            .tracking(0.6)
                            .foregroundStyle(Theme.gilt)
                            .fixedSize()
                    }
                }
                Text(line)
                    .font(.system(.footnote, design: .serif))
                    .foregroundStyle(Theme.ink.opacity(glance ? 0.55 : 0.72))
            }
            Spacer(minLength: 0)
            WhenMark(at: person.last)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .plaque()
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens their visits")
        .accessibilityIdentifier("visitor")
    }

    // What they read, each part held whole so a line never breaks inside one.
    private var line: String {
        [person.visits == 1 ? "one visit" : "\(person.visits) visits",
         person.pages == 1 ? "one page" : "\(person.pages) pages",
         Told.words(person.seconds)]
            .map { $0.replacingOccurrences(of: " ", with: "\u{00A0}") }
            .joined(separator: "\u{00A0}\u{00B7} ")
    }
}

// A person's visits: who they are in plain words, then each visit a leaf
// with its pages in order and the time spent on each, the way a docent
// would tell it. On the book's own glass; the word at its head, or a swipe
// from the left edge, turns back.
private struct PersonPage: View {
    let person: HouseClient.Visitor
    let back: () -> Void
    @State private var detail: HouseClient.Visitor?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                Text("\u{2039}  book")
                    .font(Theme.label())
                    .tracking(1)
                    .foregroundStyle(Theme.gilt)
                    .padding(.horizontal, 6)
                    .frame(minWidth: 88, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { back() }
                    .accessibilityLabel("Back to the guest book")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("book back")
                    .padding(.top, 22)
                header(detail ?? person)
                if let visits = detail?.visitList, !visits.isEmpty {
                    Text(visits.count == 1 ? "The visit" : "The visits")
                        .font(Theme.label())
                        .tracking(1)
                        .foregroundStyle(Theme.gilt)
                        .padding(.horizontal, 6)
                        .padding(.top, 12)
                    ForEach(visits) { visit in
                        VisitLeaf(visit: visit)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .simultaneousGesture(
            DragGesture(minimumDistance: 24)
                .onEnded { drag in
                    if drag.startLocation.x < 44, drag.translation.width > 70, abs(drag.translation.height) < 60 { back() }
                }
        )
        .task { await load() }
    }

    private func header(_ p: HouseClient.Visitor) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(p.placeSaid)
                .font(.system(.title3, design: .serif).weight(.medium))
                .foregroundStyle(Theme.ink)
            VStack(alignment: .leading, spacing: 3) {
                if let how = p.howSaid { Text(how) }
                if let reads = p.readsSaid { Text(reads) }
                if p.masked, let real = p.realRegion, !real.isEmpty {
                    Text("Behind a proxy; the device's clock says \(real).")
                }
                Text(came(p))
            }
            .font(.system(.footnote, design: .serif))
            .foregroundStyle(Theme.ink.opacity(0.72))
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plaque()
    }

    private func came(_ p: HouseClient.Visitor) -> String {
        let first = Date(timeIntervalSince1970: Double(p.first)).formatted(.dateTime.month(.abbreviated).day())
        let visits = p.visits == 1 ? "once" : "\(p.visits) times"
        let from = p.source == "direct" || p.source.isEmpty ? "came straight here" : "came by \(p.source)"
        return "First seen \(first), \(visits), \(Told.words(p.seconds)) in all; \(from)."
    }

    // The kept page first, then the house's; a quiet house leaves the kept one.
    private func load() async {
        if detail == nil { detail = GuestBook.kept(person: person.id) }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty,
              let fresh = try? await HouseClient(baseAddress: address).visitor(person.id) else { return }
        detail = fresh
        GuestBook.keep(person: fresh)
    }
}

// One visit: when, how long, from where; then the journey, one line per
// page with the seconds it held them, and any link they followed out.
private struct VisitLeaf: View {
    let visit: HouseClient.Visit

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(Date(timeIntervalSince1970: Double(visit.at)).formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute()))
                    .font(.system(.subheadline, design: .serif))
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                Text(Told.words(visit.seconds))
                    .font(Theme.label(.caption))
                    .tracking(0.6)
                    .foregroundStyle(Theme.gilt)
            }
            if let line = arrival {
                Text(line)
                    .font(.system(.footnote, design: .serif))
                    .foregroundStyle(Theme.ink.opacity(0.72))
            }
            if !visit.steps.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(visit.steps.enumerated()), id: \.offset) { i, step in
                        if i > 0 {
                            Rectangle().fill(Theme.gilt.opacity(0.22)).frame(height: 0.5)
                        }
                        HStack(alignment: .firstTextBaseline) {
                            Text(step.name)
                                .font(.system(.callout, design: .serif))
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Text(step.seconds > 0 ? Told.words(step.seconds) : "passed through")
                                .font(.system(.caption, design: .serif))
                                .foregroundStyle(Theme.ink.opacity(0.6))
                                .fixedSize()
                        }
                        .padding(.vertical, 6)
                    }
                }
                .padding(.top, 2)
            }
            if let links = visit.links, !links.isEmpty {
                ForEach(links, id: \.self) { href in
                    Text("followed \(Self.plain(href))")
                        .font(.system(.caption, design: .serif).italic())
                        .foregroundStyle(Theme.ink.opacity(0.7))
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plaque()
    }

    private var arrival: String? {
        var bits: [String] = []
        if let source = visit.source, source != "direct", !source.isEmpty { bits.append("by \(source)") }
        if let device = visit.device, let said = Told.device(device) { bits.append(said.prefix(1).lowercased() + said.dropFirst()) }
        if let scroll = visit.scroll, scroll > 0 { bits.append("read \(scroll) percent of the way down") }
        return bits.isEmpty ? nil : bits.joined(separator: ", ")
    }

    private static func plain(_ href: String) -> String {
        var s = href
        for prefix in ["https://", "http://", "www."] where s.hasPrefix(prefix) { s = String(s.dropFirst(prefix.count)) }
        while s.hasSuffix("/") { s.removeLast() }
        return s
    }
}

// When someone was last here, lettered like a due mark: the day, saffron
// if today.
private struct WhenMark: View {
    let at: Int

    var body: some View {
        let date = Date(timeIntervalSince1970: Double(at))
        let today = Calendar.current.isDateInToday(date)
        VStack(alignment: .trailing, spacing: 0) {
            Text(today ? "today" : date.formatted(.dateTime.weekday(.abbreviated)))
                .font(Theme.label(.caption))
                .tracking(0.6)
            if !today {
                Text(date.formatted(.dateTime.day().month(.abbreviated)))
                    .font(.system(.footnote, design: .serif))
            }
        }
        .foregroundStyle(today ? Theme.saffron : Theme.gilt)
        .fixedSize()
        .layoutPriority(1)
    }
}

// What the house keeps as codes, said the way a person would.
private enum Told {
    static func words(_ seconds: Int) -> String {
        switch seconds {
        case ..<1: return "a glance"
        case ..<60: return "\(seconds) seconds"
        case ..<3600:
            let m = seconds / 60
            return m == 1 ? "a minute" : "\(m) minutes"
        default:
            let h = seconds / 3600
            let m = (seconds % 3600) / 60
            return (h == 1 ? "an hour" : "\(h) hours") + (m > 0 ? " \(m) min" : "")
        }
    }

    // "mobile Android" is an Android phone; "Desktop macOS" is a Mac.
    static func device(_ raw: String) -> String? {
        let s = raw.lowercased()
        if s.isEmpty || s == "?" { return nil }
        if s.contains("iphone") { return "An iPhone" }
        if s.contains("ipad") { return "An iPad" }
        if s.contains("android") { return s.contains("tablet") ? "An Android tablet" : "An Android phone" }
        if s.contains("windows") { return "A Windows computer" }
        if s.contains("mac") { return "A Mac" }
        if s.contains("linux") || s.contains("chrome os") { return "A Linux computer" }
        if s.contains("mobile") { return "A phone" }
        if s.contains("desktop") { return "A computer" }
        return raw.prefix(1).uppercased() + raw.dropFirst()
    }

    // "Bharti Airtel Limited" is Bharti Airtel.
    static func network(_ raw: String) -> String? {
        var words = raw.split(separator: " ").map(String.init)
        let tails: Set<String> = ["limited", "ltd", "ltd.", "inc", "inc.", "llc", "corp", "corp.", "corporation",
                                  "co.", "company", "plc", "gmbh", "s.a.", "sa", "pvt", "pvt.", "private"]
        while let last = words.last, tails.contains(last.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ","))) {
            words.removeLast()
        }
        let said = words.joined(separator: " ").trimmingCharacters(in: CharacterSet(charactersIn: ", "))
        return said.isEmpty || said == "?" ? nil : said
    }

    // "en-IN,en-GB,hi" is English and Hindi.
    static func languages(_ raw: String) -> String? {
        var names: [String] = []
        for tag in raw.split(separator: ",") {
            let code = (tag.split(separator: ";").first?.split(separator: "-").first ?? "")
                .trimmingCharacters(in: .whitespaces).lowercased()
            guard !code.isEmpty, let name = Locale(identifier: "en_US").localizedString(forLanguageCode: code),
                  !names.contains(name) else { continue }
            names.append(name)
        }
        guard !names.isEmpty else { return nil }
        return ListFormatter.localizedString(byJoining: Array(names.prefix(3)))
    }
}

extension HouseClient.Visitor {
    // "Shimla, IN" is Shimla, India: a country's code said as its name.
    var placeSaid: String {
        let parts = place.components(separatedBy: ", ")
        guard parts.count > 1, let code = parts.last, code.count == 2, code == code.uppercased(),
              let name = Locale(identifier: "en_US").localizedString(forRegionCode: code) else { return place }
        return (parts.dropLast() + [name]).joined(separator: ", ")
    }

    // The device and the line it came on, in one plain sentence.
    var howSaid: String? {
        let thing = Told.device(device)
        let on = Told.network(network)
        let line: String? = switch kind.lowercased() {
        case "mobile": "a mobile line"
        case "home": "a home line"
        case "an office", "office", "business": "an office line"
        default: nil
        }
        let via: String? = switch (on, line) {
        case let (on?, line?): "on \(on), \(line)"
        case let (on?, nil): "on \(on)"
        case let (nil, line?): "on \(line)"
        default: nil
        }
        switch (thing, via) {
        case let (thing?, via?): return "\(thing), \(via)."
        case let (thing?, nil): return "\(thing)."
        case let (nil, via?): return via.prefix(1).uppercased() + via.dropFirst() + "."
        default: return nil
        }
    }

    var readsSaid: String? {
        guard let languages, let names = Told.languages(languages) else { return nil }
        return "Reads \(names)."
    }
}

// Someone come since the last look: a single gilt point, never a count.
struct NewPoint: View {
    var color: Color = Theme.giltOnArt

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
            .accessibilityLabel("New")
    }
}

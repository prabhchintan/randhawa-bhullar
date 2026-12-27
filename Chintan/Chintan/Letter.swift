import SwiftUI

// The morning letter, hung in the app (Prab, 2026-11-21, the study: "we could
// either devise a way for me to read them in the app, or I could respond to
// the emails ... I would prefer them to be in app but not fully sure if my
// behavior will translate. We could run both"). The same issue the mail
// carries, as the house's own pieces: the opening, the painting, the teacher,
// the lesson, the long things, the voices on X, the wide net, the house. The
// tap ledger notes how long each piece stood on the screen and which link he
// opened, so the house learns what landed by watching and never asks.
struct LetterIssue: Codable, Equatable {
    struct Piece: Codable, Equatable, Identifiable {
        struct Link: Codable, Equatable {
            let label: String
            let url: String
        }
        let id: String
        let kind: String
        var kicker: String?
        var title: String?
        var meta: String?
        var image: String?
        var body: [String]?
        var points: [String]?
        var quotes: [String]?
        var why: String?
        var links: [Link]?
    }

    let issue: Int
    var date: String?
    var dateWords: String?
    var subject: String?
    let pieces: [Piece]

    enum CodingKeys: String, CodingKey {
        case issue, date, subject, pieces
        case dateWords = "date_words"
    }
}

// The issue as last read: from the house when it is in reach, else by the
// road (the worker keeps the newest issue), else the copy the phone kept.
// The last seven issues stay on the phone with their pictures, so the letter
// opens whole out of reach and yesterday's is one move from today's end.
// The newest number he has opened is kept, so Home can say an issue is unread;
// and his place in each issue, so reopening returns to where he was.
@MainActor final class LetterStore: ObservableObject {
    static let shared = LetterStore()

    @Published private(set) var issue: LetterIssue?
    @Published private(set) var loaded = false
    @Published private(set) var opened = UserDefaults.standard.integer(forKey: LetterStore.openedKey)
    // The numbers of the issues the phone holds, newest first.
    @Published private(set) var past: [Int] = []
    // An issue asked for by its number (a tapped notice); the letter takes it up.
    @Published var wanted: Int?

    private static let openedKey = "letter.opened"
    private static let file = Kept.file("letter.json")
    private static let shelf = Kept.folder("letters")
    private static let most = 7
    private var older: [Int: LetterIssue] = [:]

    private init() {
        if let data = try? Data(contentsOf: Self.file) {
            issue = try? JSONDecoder().decode(LetterIssue.self, from: data)
            // The one issue kept before the shelf began joins it.
            if let issue, !FileManager.default.fileExists(atPath: Self.leaf(issue.issue).path) {
                Kept.write(data, to: Self.leaf(issue.issue))
            }
        }
        past = Self.numbers()
    }

    private static func leaf(_ no: Int) -> URL { shelf.appendingPathComponent("\(no).json") }

    private static func numbers() -> [Int] {
        ((try? FileManager.default.contentsOfDirectory(atPath: shelf.path)) ?? [])
            .compactMap { $0.hasSuffix(".json") ? Int($0.dropLast(5)) : nil }
            .sorted(by: >)
    }

    // A kept issue by its number.
    func kept(_ no: Int) -> LetterIssue? {
        if no == issue?.issue { return issue }
        if let held = older[no] { return held }
        guard let data = try? Data(contentsOf: Self.leaf(no)),
              let old = try? JSONDecoder().decode(LetterIssue.self, from: data) else { return nil }
        older[no] = old
        return old
    }

    func markOpened(_ no: Int) {
        guard no > opened else { return }
        opened = no
        UserDefaults.standard.set(no, forKey: Self.openedKey)
    }

    // His place in an issue: the piece that led the screen when he left.
    static func place(in no: Int) -> String? { UserDefaults.standard.string(forKey: "letter.place.\(no)") }

    static func keep(place: String?, in no: Int) {
        if let place {
            UserDefaults.standard.set(place, forKey: "letter.place.\(no)")
        } else {
            UserDefaults.standard.removeObject(forKey: "letter.place.\(no)")
        }
    }

    func read() async {
        defer { loaded = true }
        var data: Data?
        if let address = Keychain.loadHouseAddress(), !address.isEmpty {
            data = try? await HouseClient(baseAddress: address).letter()
        }
        if data == nil { data = await Road.letter() }
        if let data, let fresh = try? JSONDecoder().decode(LetterIssue.self, from: data), !fresh.pieces.isEmpty,
           // Never an older issue over a newer one the phone already holds.
           (issue?.issue ?? 0) <= fresh.issue, fresh != issue {
            issue = fresh
            older[fresh.issue] = nil
            Kept.write(data, to: Self.file)
            Kept.write(data, to: Self.leaf(fresh.issue))
            for old in Self.numbers().dropFirst(Self.most) {
                try? FileManager.default.removeItem(at: Self.leaf(old))
                Self.keep(place: nil, in: old)
            }
            past = Self.numbers()
        }
        await bringPictures()
    }

    // Every picture of the newest issue comes down with it; what only a
    // dropped issue named leaves the phone.
    private func bringPictures() async {
        guard let issue else { return }
        await LetterPictures.shared.bring(issue.pieces.compactMap(\.image))
        let named = past.compactMap { kept($0) }.flatMap { $0.pieces.compactMap(\.image) }
        if !named.isEmpty { LetterPictures.shared.keep(only: named) }
    }
}

struct LetterView: View {
    @ObservedObject private var store = LetterStore.shared
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    // The pieces on the screen now and since when, for the tap ledger.
    @State private var onScreen: [String: Date] = [:]
    // An older issue asked for at the letter's end; nil is the newest.
    @State private var older: Int?
    // An issue asked for that the phone does not hold yet, while it comes.
    @State private var awaited: Int?
    @State private var asked = false
    // The piece that leads the screen, and whether his place is being kept
    // yet (not until the letter has returned to where he was).
    @State private var lead: String?
    @State private var keeping = false
    @State private var closing = false
    @State private var rest: CGFloat?
    // Where the laid pieces stand, held aside so a scroll redraws nothing.
    @State private var stood = Stood()

    private final class Stood {
        var feet: [String: CGFloat] = [:]
    }

    // The letter is one sheet, the way the mail is: the mail's own face (Iowan
    // Old Style), a masthead, the pieces one under another, nothing boxed (his
    // word, 2026-11-21 12:55: the font size and the presentation "more classy").
    private enum Face {
        static func roman(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("IowanOldStyle-Roman", size: size, relativeTo: style) }
        static func italic(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("IowanOldStyle-Italic", size: size, relativeTo: style) }
        static func bold(_ size: CGFloat, _ style: Font.TextStyle = .title3) -> Font { .custom("IowanOldStyle-Bold", size: size, relativeTo: style) }
    }

    // How a piece is set, by its kind. The long ones he stays on (a talk, a
    // thread, a lesson, a teacher: a minute to four each) are given a larger
    // hand, the whole measure for their picture and the ornament around
    // them; a pick (twenty seconds) is set tight, three to a screen. The
    // leading is a book page's, near one and a half.
    private struct Cut {
        var title: CGFloat = 18
        var body: CGFloat = 16
        var leading: CGFloat = 1.75
        var gap: CGFloat = 12
        var picture: CGFloat = 320
        var deep = false
    }

    private static func cut(_ kind: String) -> Cut {
        switch kind {
        // Set a touch smaller throughout (Prab, 2026-12-25 11:22: "smaller
        // much more elegant sizing"); the leading keeps the page open.
        case "opening": Cut(body: 17, leading: 2.5, gap: 0)
        case "talk", "thread", "lesson", "teacher": Cut(title: 22, body: 16.5, leading: 2.25, gap: 14, picture: 460, deep: true)
        case "pick", "cricket": Cut(title: 16.5, body: 15.5, leading: 1.5, gap: 8, picture: 190)
        case "painting": Cut(picture: 520)
        default: Cut()
        }
    }

    // For the house's eyes: `--open letter-N` opens on the Nth piece,
    // `letter-end` on the ending, `letter-KIND` on the first piece of a kind
    // (`letter-deep` the first long one), `letter-marks` on a pick with its
    // marks given and the row's second half open.
    var eyes: String?

    private var issue: LetterIssue? {
        // Never the letter before, passed off as the one he asked for.
        if awaited != nil { return nil }
        return older.flatMap(store.kept) ?? store.issue
    }

    // The issue a notice named: turned to at once when the phone holds it,
    // else waited for on the bare sheet; one that does not come leaves the
    // newest the phone has.
    private func take(_ no: Int?, _ proxy: ScrollViewProxy) {
        guard let no else { return }
        store.wanted = nil
        settleAll()
        onScreen = [:]
        if store.kept(no) != nil {
            older = no == store.issue?.issue ? nil : no
            proxy.scrollTo("head", anchor: .top)
            return
        }
        older = nil
        awaited = no
        // The first reading, on opening, is already on its way.
        guard asked else { return }
        Task {
            await store.read()
            awaited = nil
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    pull
                    heading
                        .padding(.top, 18)
                        .id("head")
                    if let issue {
                        ForEach(Array(issue.pieces.enumerated()), id: \.element.id) { n, piece in
                            VStack(alignment: .leading, spacing: 0) {
                                if n > 0 { rule(before: piece, after: issue.pieces[n - 1]) }
                                leaf(piece, in: issue)
                            }
                            .id(piece.id)
                            .background {
                                // Each piece says where its own foot stands. A lazy
                                // page drops preferences from the pieces it lays late.
                                GeometryReader { g in
                                    Color.clear.onChange(of: g.frame(in: .named("letter")).maxY, initial: true) { _, foot in
                                        stood.feet[piece.id] = foot
                                        led(issue)
                                    }
                                }
                            }
                            .onAppear { onScreen[piece.id] = .now }
                            .onDisappear {
                                stood.feet[piece.id] = nil
                                settle(piece.id, in: issue)
                            }
                        }
                        ending(issue, proxy)
                            .id("end")
                    } else if store.loaded, awaited == nil {
                        Text("The letter comes in the morning.")
                            .font(Face.italic(17))
                            .foregroundStyle(Theme.ink.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)
                            .padding(.top, 30)
                    }
                }
                .padding(.horizontal, 28)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .coordinateSpace(name: "letter")
            .scrollIndicators(.hidden)
            // Pulled well down from its head, the letter is put away.
            // Measured from where the head rests, which the first reading gives.
            .onPreferenceChange(Pull.self) { at in
                guard let rest else { rest = at; return }
                guard at - rest > 84, !closing else { return }
                closing = true
                dismiss()
            }
            .task(id: issue?.issue) { await arrive(proxy) }
            .onChange(of: store.wanted, initial: true) { _, no in take(no, proxy) }
        }
        .safeAreaInset(edge: .top, spacing: 0) { band }
        .background(Theme.plaque.ignoresSafeArea())
        .task {
            await store.read()
            asked = true
            awaited = nil
            Marks.shared.flush()
        }
        // The clock takes the paper's ink while the letter is open: graphite
        // on bone by day, bone on lamp black by night, never bone on bone.
        .onChange(of: scheme, initial: true) { _, now in Clock.dark(now == .light) }
        .onChange(of: phase) { _, now in
            if now != .active { settleAll() }
        }
        .onDisappear {
            settleAll()
            Taps.shared.end("letter")
            Clock.dark(false)
        }
    }

    // His place: the piece that leads the screen (the first whose foot is
    // still well below the band), kept as it changes, so even an app ended
    // by the system returns him to it. Read from where the pieces stand,
    // never from which the lazy page happens to hold.
    private func led(_ issue: LetterIssue) {
        guard keeping else { return }
        let first = issue.pieces.first { (stood.feet[$0.id] ?? -1) > 96 }?.id
        guard let first, first != lead else { return }
        lead = first
        LetterStore.keep(place: first == issue.pieces.first?.id ? nil : first, in: issue.issue)
    }

    // The letter opened, or turned to another issue: noted on the ledger,
    // marked read, and returned to where he was in it.
    private func arrive(_ proxy: ScrollViewProxy) async {
        // A notice may turn the letter to another issue as it opens: the
        // arrival it overtakes marks nothing read and moves nothing.
        guard let issue, store.wanted == nil, !Task.isCancelled else { return }
        Taps.shared.end("letter")
        Taps.shared.begin("letter", id: String(issue.issue))
        store.markOpened(issue.issue)
        keeping = false
        if let word = eyes, word.hasPrefix("letter-"), older == nil {
            try? await Task.sleep(for: .seconds(1.2))
            let to = String(word.dropFirst(7))
            if to == "end" {
                // A lazy page only guesses its own length: asked again as it is laid.
                for _ in 0..<4 {
                    proxy.scrollTo("end", anchor: .bottom)
                    try? await Task.sleep(for: .seconds(0.4))
                }
            } else if let piece = Self.staged(to, in: issue) {
                if to == "marks" {
                    let thing = "\(issue.issue)|\(piece.id)"
                    for mark in ["more", "keep"] where !Marks.shared.has("letter", thing, mark) {
                        Marks.shared.toggle("letter", thing, mark, title: piece.title ?? "")
                    }
                }
                proxy.scrollTo(piece.id, anchor: to == "marks" ? .center : .top)
            }
        } else if let place = LetterStore.place(in: issue.issue), issue.pieces.contains(where: { $0.id == place }) {
            // A beat for the page to be laid, then straight there, no ride down.
            try? await Task.sleep(for: .seconds(0.12))
            guard !Task.isCancelled else { return }
            proxy.scrollTo(place, anchor: .top)
            try? await Task.sleep(for: .seconds(0.3))
        }
        guard !Task.isCancelled else { return }
        lead = nil
        keeping = true
        led(issue)
    }

    private static func staged(_ word: String, in issue: LetterIssue) -> LetterIssue.Piece? {
        if let n = Int(word) { return issue.pieces.indices.contains(n) ? issue.pieces[n] : nil }
        switch word {
        case "deep": return issue.pieces.first { cut($0.kind).deep }
        case "marks", "picks": return issue.pieces.first { $0.kind == "pick" }
        default: return issue.pieces.first { $0.kind == word }
        }
    }

    private func settle(_ id: String, in issue: LetterIssue) {
        guard let since = onScreen.removeValue(forKey: id) else { return }
        let secs = Date.now.timeIntervalSince(since)
        // A piece only passed on the way down is not a reading.
        if secs >= 1 { Taps.shared.note("letter.piece", id: "\(issue.issue)|\(id)", secs: secs) }
    }

    private func settleAll() {
        guard let issue else { return }
        for id in Array(onScreen.keys) { settle(id, in: issue) }
    }

    // How far the page's head has been pulled below its place.
    private struct Pull: PreferenceKey {
        static let defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
    }

    private var pull: some View {
        GeometryReader { g in
            Color.clear.preference(key: Pull.self, value: g.frame(in: .named("letter")).minY)
        }
        .frame(height: 0)
    }

    // The band over the page: the way back at the left, and quietly at the
    // right how far along he is. The paper runs up under the clock.
    private var band: some View {
        HStack(alignment: .center) {
            Text("HOME")
                .font(.system(size: 11, weight: .medium))
                .tracking(1.6)
                .foregroundStyle(Theme.gilt)
                .frame(minWidth: 64, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { dismiss() }
                .accessibilityLabel("Back to Home")
                .accessibilityAddTraits(.isButton)
                .accessibilityIdentifier("letter close")
            Spacer()
            if let along {
                Text(along)
                    .font(.system(size: 11, weight: .medium))
                    .tracking(1.2)
                    .foregroundStyle(Theme.ink.opacity(0.56))
                    .accessibilityLabel("Piece " + along.replacingOccurrences(of: " OF ", with: " of "))
                    .accessibilityIdentifier("letter place")
            }
        }
        .padding(.horizontal, 28)
        .frame(height: 40)
        .background(Theme.plaque.ignoresSafeArea(edges: .top))
    }

    private var along: String? {
        guard let issue, let lead, let n = issue.pieces.firstIndex(where: { $0.id == lead }), n > 0 else { return nil }
        return "\(n + 1) OF \(issue.pieces.count)"
    }

    // The masthead, as the mail letters it.
    private var heading: some View {
        VStack(spacing: 0) {
            Text("NICHOR")
                .font(Face.roman(24, .title))
                .tracking(9)
                .padding(.leading, 9)
                .foregroundStyle(Theme.ink)
            Text("THE LONG THINGS AND THE WIDE NET, FOR PRAB")
                .font(.system(size: 10, weight: .medium))
                .tracking(1.6)
                .foregroundStyle(Theme.gilt)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
            Rectangle()
                .fill(Theme.gilt)
                .frame(width: 72, height: 1)
                .padding(.top, 20)
                .padding(.bottom, 14)
            Text(headLine.plainDashes)
                .font(Face.italic(14, .footnote))
                .foregroundStyle(Theme.ink.opacity(0.62))
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 30)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("masthead")
    }

    private var headLine: String {
        if let awaited { return "No. \(awaited) is on its way" }
        guard let issue else { return store.loaded ? "No letter yet" : "" }
        return [issue.dateWords, "No. \(issue.issue)"].compactMap { $0 }.joined(separator: " \u{00B7} ")
    }

    // Between two pieces. Around a long piece or a painting, the gilt
    // ornament with room; between two short ones, a hairline, so a run of
    // picks reads as a column and not as a ceremony each.
    @ViewBuilder private func rule(before piece: LetterIssue.Piece, after last: LetterIssue.Piece) -> some View {
        let grand = [piece, last].contains { Self.cut($0.kind).deep || $0.kind == "painting" || $0.kind == "opening" }
        if grand {
            Text("\u{00B7}   \u{00B7}   \u{00B7}")
                .font(Face.roman(20))
                .foregroundStyle(Theme.gilt)
                .frame(maxWidth: .infinity)
                .padding(.top, last.kind == "opening" ? 22 : 14)
                .padding(.bottom, 22)
                .accessibilityHidden(true)
        } else {
            Rectangle()
                .fill(Theme.gilt.opacity(0.32))
                .frame(height: 0.5)
                .padding(.top, 2)
                .padding(.bottom, 18)
                .accessibilityHidden(true)
        }
    }

    // The letter's end: the colophon, the road to the letter before (and
    // back to the newest), and the way home, all clear of the phone's foot.
    private func ending(_ issue: LetterIssue, _ proxy: ScrollViewProxy) -> some View {
        let before = store.past.first { $0 < issue.issue }
        let newest = store.issue.flatMap { $0.issue > issue.issue ? $0.issue : nil }
        return VStack(spacing: 0) {
            Rectangle().fill(Theme.gilt).frame(width: 72, height: 1)
            Text("a letter from chintan")
                .font(.system(size: 11, weight: .medium))
                .tracking(1.2)
                .foregroundStyle(Theme.ink.opacity(0.5))
                .padding(.top, 16)
                .padding(.bottom, 26)
            if let newest { turn("The newest letter", to: newest, proxy) }
            if let before { turn("The letter before", to: before, proxy) }
            Text("HOME")
                .font(.system(size: 11, weight: .medium))
                .tracking(1.6)
                .foregroundStyle(Theme.gilt)
                .frame(minWidth: 120, minHeight: 48)
                .contentShape(Rectangle())
                .onTapGesture { dismiss() }
                .accessibilityLabel("Back to Home")
                .accessibilityAddTraits(.isButton)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.bottom, 72)
        // Read to its end, the issue opens from its head the next time.
        .onAppear {
            guard keeping else { return }
            keeping = false
            LetterStore.keep(place: nil, in: issue.issue)
        }
    }

    private func turn(_ name: String, to no: Int, _ proxy: ScrollViewProxy) -> some View {
        let other = store.kept(no)
        return VStack(spacing: 5) {
            Text(name.uppercased())
                .font(.system(size: 11, weight: .medium))
                .tracking(1.6)
                .foregroundStyle(Theme.gilt)
            Text(["No. \(no)", other?.subject].compactMap { $0 }.joined(separator: " \u{00B7} ").plainDashes)
                .font(Face.italic(15, .callout))
                .foregroundStyle(Theme.ink.opacity(0.78))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .padding(.bottom, 14)
        .contentShape(Rectangle())
        .onTapGesture {
            settleAll()
            onScreen = [:]
            older = no == store.issue?.issue ? nil : no
            proxy.scrollTo("head", anchor: .top)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("letter turn")
    }

    private func kicker(_ text: String) -> some View {
        Text(text.plainDashes.uppercased())
            .font(.system(size: 11, weight: .medium))
            .tracking(1.6)
            .foregroundStyle(Theme.gilt)
    }

    private func open(_ link: LetterIssue.Piece.Link, of piece: LetterIssue.Piece, in issue: LetterIssue) {
        guard let url = URL(string: link.url) else { return }
        Taps.shared.note("letter.link", id: "\(issue.issue)|\(piece.id)")
        openURL(url)
    }

    private static func paragraphs(_ body: [String]?) -> [String] {
        (body ?? []).flatMap { $0.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) } }
            .filter { !$0.isEmpty }
    }

    // A talk's own length as its meta line gives it ("58 minutes", "2 hours
    // 14 minutes"), and the meta with that taken out. A talk says how long
    // it runs; only a piece that is read says a reading time. Never both.
    private static func length(_ piece: LetterIssue.Piece) -> (said: String, rest: String)? {
        let lengthSaid = #/(?:,\s*)?\b(\d+ hours?(?: (?:and )?\d+ min(?:utes)?)?|\d+ min(?:utes)?)\b/#
        guard piece.kind == "talk", let meta = piece.meta?.plainDashes,
              let found = meta.firstMatch(of: lengthSaid) else { return nil }
        var rest = meta
        rest.removeSubrange(found.range)
        rest = rest.trimmingCharacters(in: CharacterSet(charactersIn: " ,;"))
        return (String(found.1), rest)
    }

    // A long piece that is read says how long, once it is two minutes or more.
    private static func minutes(_ piece: LetterIssue.Piece) -> String? {
        var text: [String] = piece.body ?? []
        text.append(contentsOf: piece.points ?? [])
        text.append(contentsOf: piece.quotes ?? [])
        text.append(piece.why ?? "")
        let words = text.reduce(0) { $0 + $1.split(separator: " ").count }
        let minutes = Int((Double(words) / 220).rounded())
        return minutes >= 2 ? "\(minutes) minute read" : nil
    }

    @ViewBuilder
    private func leaf(_ piece: LetterIssue.Piece, in issue: LetterIssue) -> some View {
        let centred = piece.kind == "painting"
        let cut = Self.cut(piece.kind)
        VStack(alignment: centred ? .center : .leading, spacing: 0) {
            if let image = piece.image, !image.isEmpty {
                LetterPicture(address: image, most: cut.picture)
                    .padding(.bottom, 14)
                    .onTapGesture { if let first = piece.links?.first { open(first, of: piece, in: issue) } }
            }
            if let word = piece.kicker, !word.isEmpty {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    kicker(word)
                    if cut.deep, let long = Self.length(piece)?.said ?? Self.minutes(piece) {
                        Text("\u{00B7}  " + long.uppercased())
                            .font(.system(size: 11, weight: .medium))
                            .tracking(1.6)
                            .foregroundStyle(Theme.ink.opacity(0.6))
                    }
                }
                .padding(.bottom, cut.deep ? 10 : 7)
            }
            if let title = piece.title, !title.isEmpty {
                Group {
                    if centred {
                        Text(title.plainDashes).font(Face.italic(14.5, .callout)).foregroundStyle(Theme.ink.opacity(0.7))
                    } else {
                        Text(title.plainDashes).font(Face.bold(cut.title)).foregroundStyle(Theme.ink)
                    }
                }
                .lineSpacing(2)
                .multilineTextAlignment(centred ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .contentShape(Rectangle())
                .onTapGesture { if let first = piece.links?.first { open(first, of: piece, in: issue) } }
            }
            if let meta = Self.length(piece)?.rest ?? piece.meta, !meta.isEmpty {
                Text(meta.plainDashes)
                    .font(centred ? .system(size: 10.5) : Face.italic(13.5, .footnote))
                    .tracking(centred ? 0.6 : 0)
                    .foregroundStyle(Theme.ink.opacity(0.58))
                    .multilineTextAlignment(centred ? .center : .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            // A post's own line breaks are paragraphs here, each with its room.
            ForEach(Array(Self.paragraphs(piece.body).enumerated()), id: \.offset) { _, text in
                Text(text.plainDashes)
                    .font(Face.roman(cut.body))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(cut.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, cut.gap)
            }
            if let points = piece.points, !points.isEmpty {
                kicker("Worth knowing")
                    .padding(.top, 22)
                ForEach(Array(points.enumerated()), id: \.offset) { n, text in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(n + 1)")
                            .font(Face.roman(14, .callout))
                            .foregroundStyle(Theme.gilt)
                            .frame(width: 18, alignment: .leading)
                        Text(text.plainDashes)
                            .font(Face.roman(16))
                            .foregroundStyle(Theme.ink)
                            .lineSpacing(1.75)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 10)
                }
            }
            ForEach(Array((piece.quotes ?? []).enumerated()), id: \.offset) { _, text in
                Text("\u{201C}" + text.plainDashes + "\u{201D}")
                    .font(Face.italic(16))
                    .foregroundStyle(Theme.ink.opacity(0.82))
                    .lineSpacing(1.75)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 16)
                    .padding(.vertical, 2)
                    .overlay(alignment: .leading) { Rectangle().fill(Theme.gilt).frame(width: 2) }
                    .padding(.top, 16)
            }
            if let why = piece.why, !why.isEmpty {
                kicker("For you")
                    .padding(.top, 22)
                Text(why.plainDashes)
                    .font(Face.roman(16.5))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(1.75)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: centred ? .center : .leading)
        // His marks on the piece, and on the same line the piece's way out;
        // the opening is the letter's own voice and takes none.
        if piece.kind != "opening" {
            let brief = Self.brief(piece.links)
            if !centred, !brief { sources(piece, in: issue) }
            MarkRow(surface: "letter", thing: "\(issue.issue)|\(piece.id)",
                    title: piece.title ?? piece.kicker ?? piece.kind, url: piece.links?.first?.url ?? "",
                    startsOpen: eyes == "letter-marks" && piece.id == Self.staged("marks", in: issue)?.id) {
                if !centred, brief { ways(piece, in: issue) }
            }
            .padding(.top, 4)
        }
    }

    // Whether a piece's links are short words ("watch", "the page") that
    // sit at the far end of its mark row; a source named at length (a talk's
    // whole title) stands on a line of its own under the piece.
    private static func brief(_ links: [LetterIssue.Piece.Link]?) -> Bool {
        let shown = (links ?? []).prefix(2)
        return shown.reduce(0) { $0 + $1.label.count } <= 22 && shown.allSatisfy { $0.label.count <= 16 }
    }

    private func sources(_ piece: LetterIssue.Piece, in issue: LetterIssue) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array((piece.links ?? []).prefix(3).enumerated()), id: \.offset) { _, link in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(link.label.plainDashes)
                        .font(Face.italic(14.5, .callout))
                        .foregroundStyle(Theme.ink.opacity(0.82))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\u{2197}")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.gilt)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { open(link, of: piece, in: issue) }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isLink)
            }
        }
        .padding(.top, 10)
    }

    // A piece's links, lettered at the far end of its mark row.
    private func ways(_ piece: LetterIssue.Piece, in issue: LetterIssue) -> some View {
        HStack(spacing: 18) {
            ForEach(Array((piece.links ?? []).prefix(2).enumerated()), id: \.offset) { _, link in
                Text(link.label.uppercased() + " \u{2197}")
                    .font(.system(size: 11, weight: .medium))
                    .tracking(1.6)
                    .foregroundStyle(Theme.gilt)
                    .lineLimit(1)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                    .onTapGesture { open(link, of: piece, in: issue) }
                    .accessibilityLabel(link.label)
                    .accessibilityAddTraits(.isLink)
            }
        }
    }
}

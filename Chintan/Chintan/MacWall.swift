import SwiftUI
import UIKit

// The Mac is a wall: the painting full screen, its label in the corner, the
// week's column and the Imbox down the right side, and a click that steps
// through the label's letterings. All of it lives here, apart from the
// phone's Home (the shell of 2026-12-25), so neither reads the other's code.
#if targetEnvironment(macCatalyst)
// The wall's one setting, in the menu bar that comes down over the full
// screen: how often it turns to the next painting.
struct WallMenu: Commands {
    @AppStorage(WallPace.key) private var minutes = WallPace.standard

    var body: some Commands {
        CommandMenu("Wall") {
            Picker("Turn Every", selection: $minutes) {
                ForEach(WallPace.choices, id: \.self) { m in
                    Text(m == 60 ? "1 Hour" : "\(m) Minutes").tag(m)
                }
            }
        }
    }
}

// The Mac is a wall: no title, no toolbar, and the window full screen on
// launch, so the menu bar and the Dock step away and the painting is the room.
// Catalyst has no word for full screen of its own; AppKit's window is asked
// by name, once.
@MainActor
enum Wall {
    private static var filled = false

    static func fill() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            scene.titlebar?.titleVisibility = .hidden
            scene.titlebar?.toolbar = nil
        }
        guard !filled, !ProcessInfo.processInfo.arguments.contains("--windowed") else { return }
        filled = true
        // The window is made a beat after the scene says it is active.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            guard let app = (NSClassFromString("NSApplication") as? NSObject.Type)?.value(forKey: "sharedApplication") as? NSObject,
                  let windows = app.value(forKey: "windows") as? [NSObject] else { return }
            for window in windows where (window.value(forKey: "canBecomeMainWindow") as? Bool) == true {
                let mask = (window.value(forKey: "styleMask") as? UInt) ?? 0
                if mask & (1 << 14) == 0 { window.perform(NSSelectorFromString("toggleFullScreen:"), with: nil) }
            }
        }
        if ProcessInfo.processInfo.arguments.contains("--say-window") { say(); hearPhotos() }
    }

    // For the house's eyes (`--say-window`, wall.sh only): yantar's display
    // could not be photographed when the sprint ran unattended (sprint 57,
    // "could not create image from display"), so on SIGUSR1 the wall draws
    // its own window and says it on standard output, one line, "wall-photo"
    // and a base64 JPEG. It is the wall's drawing of itself, not the screen.
    private static var photoSource: DispatchSourceSignal?

    private static func hearPhotos() {
        signal(SIGUSR1, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        source.setEventHandler { MainActor.assumeIsolated { photograph() } }
        source.resume()
        photoSource = source
    }

    private static func photograph() {
        let window = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.windows.first { $0.isKeyWindow } ?? ($0 as? UIWindowScene)?.windows.first }
            .first
        guard let window, window.bounds.width > 0 else {
            print("wall-photo none"); fflush(stdout); return
        }
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { context in
            if !window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) {
                window.layer.render(in: context.cgContext)
            }
        }
        guard let jpeg = image.jpegData(compressionQuality: 0.85) else {
            print("wall-photo none"); fflush(stdout); return
        }
        print("wall-photo", jpeg.base64EncodedString())
        fflush(stdout)
    }

    // For the house's eyes (`--say-window`, wall.sh only): twice a second the
    // wall writes Caches/wall-state, "full" when its window is full screen,
    // in front and on the space in view, "window" when it is up but not that.
    // The runner cannot read the window server's list, so the wall says it.
    // It says it on its standard output too, one line at each change, since
    // the runner is not let into the wall's container either (2026-09-27:
    // "NO WINDOW" over a photograph full of the wall); `open --stdout` hands
    // that line to a file the runner owns.
    private static func say() {
        let file = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("wall-state")
        Task { @MainActor in
            var said = ""
            while true {
                var state = "window"
                if let app = (NSClassFromString("NSApplication") as? NSObject.Type)?.value(forKey: "sharedApplication") as? NSObject,
                   (app.value(forKey: "isActive") as? Bool) == true,
                   let windows = app.value(forKey: "windows") as? [NSObject] {
                    let full = windows.contains { w in
                        ((w.value(forKey: "styleMask") as? UInt) ?? 0) & (1 << 14) != 0
                            && (w.value(forKey: "isOnActiveSpace") as? Bool) == true
                            && (w.value(forKey: "isVisible") as? Bool) == true
                    }
                    if full { state = "full" }
                }
                try? Data(state.utf8).write(to: file, options: .atomic)
                if state != said {
                    said = state
                    print("wall-state", state)
                    fflush(stdout)
                }
                try? await Task.sleep(for: .seconds(0.5))
            }
        }
    }
}

// How often the Mac wall turns: 5, 15, 30 or 60 minutes, 15 unless changed
// in the wall's menu. `--turn SECONDS` is the house's eyes' own quick pace.
enum WallPace {
    static let key = "wall.minutes"
    static let standard = 15
    static let choices = [5, 15, 30, 60]

    struct Turn: Equatable {
        let minutes: Int
        let turned: Int
    }

    static func seconds(_ minutes: Int) -> Double {
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--turn"), i + 1 < args.count, let s = Double(args[i + 1]), s > 0 { return s }
        return Double(choices.contains(minutes) ? minutes : standard) * 60
    }
}

// The wall's label: the title, the artist, the year and the credit, small in
// the bottom right corner over a short shade, the way a museum letters a
// wall. One view over the wall and the painting alone alike, so a click that
// puts the wall away leaves it exactly where it stood (Prab, 2026-09-27
// 13:14: the same view, same place, same size). It changes with the
// painting, as slowly as the painting does, and letters it as the house says.
private struct WallLabel: View {
    @EnvironmentObject private var gallery: Gallery
    let letters: WallLetters

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if letters != .off {
                // Held dark out past the label's left edge before it falls
                // away, as the column's is: on a pale work the detailed card
                // lost its second line (the wall's own drawing, sprint 58).
                RadialGradient(stops: [.init(color: Theme.lampBlack.opacity(0.78), location: 0),
                                       .init(color: Theme.lampBlack.opacity(0.6), location: 0.5),
                                       .init(color: Theme.lampBlack.opacity(0), location: 1)],
                               center: .bottomTrailing, startRadius: 0,
                               endRadius: WallLettering.unit * (letters == .detailed ? 720 : 640))
                    .transition(.opacity)
            }
            if letters != .off, let p = gallery.painting, p.title != nil {
                WallLettering(painting: p, letters: letters)
                    .shadow(color: .black.opacity(0.5), radius: 4)
                    .padding(.trailing, WallLettering.trailing)
                    .padding(.bottom, WallLettering.bottom)
                    .id(p.key + "\(letters)")
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 2.6), value: gallery.painting?.key)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// The board on the wall: a narrow column down the right side, its head at
// the wall's top, the way a museum letters a room's list of works. Today and
// each day left in the week, the day's name small in gilt, its things under
// it in the serif, the hour apart; the week's later things stay the phone's.
// Over a short shade from the corner, so it reads on any work. Home reads the
// board every minute and hands it here only when it changed; a thing new to
// the column fades in, one gone fades out, the rest stand still. A click on a
// thing opens its Done under it, the board's one action, as on the phone; a
// click on Done tells the house, and the thing leaves once the house has it.
// Under the week, his Imbox: sender, subject and when, a label and never a
// to-do; a click on a line opens it in HEY, nothing sent or filed from here.
struct WallBoard: View {
    let shelves: [BoardSection]
    let titles: [String: BoardItem.Short]
    var mail: HouseClient.Mail?
    // When the Imbox last answered, once it has gone quiet; nil while it answers.
    var quietSince: Date?
    // So the column never runs down onto the label in the same corner; the
    // week gives up two things when the Imbox stands under it.
    private var most: Int { letters.isEmpty ? 9 : 7 }
    private static let mostMail = 4

    @Environment(\.openURL) private var openURL

    @State private var open: String?
    @State private var sending: String?
    @State private var refused: [String: String] = [:]
    @State private var gone: Set<String> = []

    private var u: CGFloat { WallLettering.unit }

    // The board as read, less what the wall has marked done since.
    private var kept: [BoardSection] {
        shelves.compactMap { shelf in
            let items = shelf.items.filter { !gone.contains($0.key) }
            return items.isEmpty ? nil : BoardSection(title: shelf.title, items: items, named: shelf.named)
        }
    }

    private var letters: [HouseClient.Mail.Line] { Array((mail?.mail ?? []).prefix(Self.mostMail)) }

    var body: some View {
        let shown = Self.cut(kept, most: most)
        ZStack(alignment: .topTrailing) {
            if !shown.isEmpty || !letters.isEmpty {
                // Held dark across the column's width before it falls away:
                // a pale work let the first words of each line go grey
                // (the wall's own drawing, sprint 58).
                RadialGradient(stops: [.init(color: Theme.lampBlack.opacity(0.78), location: 0),
                                       .init(color: Theme.lampBlack.opacity(0.6), location: 0.5),
                                       .init(color: Theme.lampBlack.opacity(0), location: 1)],
                               center: .topTrailing, startRadius: 0, endRadius: u * 720)
                    .allowsHitTesting(false)
                    .transition(.opacity)
                VStack(alignment: .leading, spacing: 16 * u) {
                    ForEach(shown, id: \.title) { shelf in
                        VStack(alignment: .leading, spacing: 5 * u) {
                            Text(shelf.title)
                                .font(.system(size: 10 * u, design: .serif).weight(.medium).smallCaps())
                                .tracking(1.2)
                                .foregroundStyle(Theme.giltOnArt)
                            ForEach(shelf.items, id: \.key) { item in
                                VStack(alignment: .leading, spacing: 7 * u) {
                                    row(item)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                open = open == item.key ? nil : item.key
                                            }
                                        }
                                    if open == item.key {
                                        // Room below, so it reads as its own thing's.
                                        doneMark(item)
                                            .padding(.bottom, 6 * u)
                                            .transition(.opacity)
                                    }
                                }
                                .transition(.opacity)
                            }
                        }
                        .transition(.opacity)
                    }
                    if left > 0 {
                        Text(left == 1 ? "and one more this week" : "and \(left) more this week")
                            .font(.system(size: 10 * u, design: .serif).italic())
                            .foregroundStyle(Theme.bone.opacity(0.7))
                    }
                    if !letters.isEmpty {
                        imbox
                            .padding(.top, shown.isEmpty ? 0 : 10 * u)
                            .transition(.opacity)
                    }
                }
                .frame(width: UIScreen.main.bounds.width * 0.2, alignment: .leading)
                .shadow(color: .black.opacity(0.5), radius: 4)
                .padding(.trailing, WallLettering.trailing)
                .padding(.top, WallLettering.bottom)
            }
        }
        .ignoresSafeArea()
        .onChange(of: shown.flatMap { $0.items.map(\.key) }, initial: true) { _, keys in
            // For the house's eyes: `--wall-open N` opens the Nth thing, again
            // whenever the one it opened has left the column (the real board
            // reads in before an invented week replaces it).
            let args = ProcessInfo.processInfo.arguments
            guard open.map(keys.contains) != true, let i = args.firstIndex(of: "--wall-open"), i + 1 < args.count,
                  let n = Int(args[i + 1]), keys.indices.contains(n) else { return }
            open = keys[n]
        }
    }

    // Done, lettered as on the phone's board: a hairline circle and the word
    // in gilt; while the house is asked, the circle turns.
    private func doneMark(_ item: BoardItem) -> some View {
        VStack(alignment: .leading, spacing: 4 * u) {
            Button {
                Task { await markDone(item) }
            } label: {
                HStack(spacing: 6 * u) {
                    ZStack {
                        Circle().strokeBorder(Theme.giltOnArt, lineWidth: 0.8)
                        if sending == item.key {
                            ProgressView().controlSize(.mini).tint(Theme.giltOnArt)
                        } else {
                            Image(systemName: "checkmark")
                                .font(.system(size: 7 * u, weight: .semibold))
                        }
                    }
                    .frame(width: 15 * u, height: 15 * u)
                    Text("Done")
                        .font(.system(size: 10 * u, design: .serif).weight(.medium).smallCaps())
                        .tracking(1.2)
                }
                .foregroundStyle(Theme.giltOnArt)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(sending != nil)
            if let words = refused[item.key] {
                Text(words)
                    .font(.system(size: 11 * u, design: .serif).italic())
                    .foregroundStyle(Theme.bone.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func markDone(_ item: BoardItem) async {
        guard !item.line.isEmpty else {
            withAnimation { refused[item.key] = "Only a thing the house wrote can be marked done." }
            return
        }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        sending = item.key
        refused[item.key] = nil
        defer { sending = nil }
        do {
            try await HouseClient(baseAddress: address).done(item.line)
            withAnimation(.easeOut(duration: 0.8)) {
                _ = gone.insert(item.key)
                open = nil
            }
        } catch HouseError.noDoor {
            withAnimation { refused[item.key] = "The house cannot take this from the wall yet." }
        } catch {
            withAnimation { refused[item.key] = "The house did not answer; still open." }
        }
    }

    // A thing in its fewest words with the hour apart in gilt, after the
    // last word so a title that wraps never splits around it; a thing whose
    // day has passed says when it fell, in saffron.
    private func row(_ item: BoardItem) -> some View {
        let short = titles[item.line] ?? item.short
        let when = item.since ?? short.hour
        return (Text(short.title.plainDashes)
            .font(.system(size: 14 * u, design: .serif))
            .foregroundStyle(Theme.bone)
         + Text(when.map { "   " + $0 } ?? "")
            .font(.system(size: 10 * u, design: .serif).smallCaps())
            .tracking(0.6)
            .foregroundStyle(item.since != nil ? Theme.saffron : Theme.giltOnArt))
            .fixedSize(horizontal: false, vertical: true)
    }

    private var left: Int { kept.reduce(0) { $0 + $1.items.count } - Self.cut(kept, most: most).reduce(0) { $0 + $1.items.count } }

    // The Imbox under a short gilt hairline, its name lettered as a day's
    // is; each line the sender small with when in gilt, the subject under it.
    private var imbox: some View {
        VStack(alignment: .leading, spacing: 5 * u) {
            Rectangle()
                .fill(Theme.giltOnArt.opacity(0.6))
                .frame(width: 28 * u, height: 0.75)
                .padding(.bottom, 9 * u)
            Text("Imbox")
                .font(.system(size: 10 * u, design: .serif).weight(.medium).smallCaps())
                .tracking(1.2)
                .foregroundStyle(Theme.giltOnArt)
            VStack(alignment: .leading, spacing: 9 * u) {
                ForEach(letters, id: \.id) { line in
                    letter(line)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard let url = URL(string: "https://app.hey.com/topics/\(line.id)") else { return }
                            openURL(url)
                        }
                        .transition(.opacity)
                }
            }
            let more = (mail?.count ?? 0) - letters.count
            if more > 0 {
                Text(more == 1 ? "and one more in the Imbox" : "and \(more) more in the Imbox")
                    .font(.system(size: 10 * u, design: .serif).italic())
                    .foregroundStyle(Theme.bone.opacity(0.7))
                    .padding(.top, 2 * u)
            }
            if let quietSince {
                Text("house quiet since " + Self.since(quietSince))
                    .font(.system(size: 10 * u, design: .serif).italic())
                    .foregroundStyle(Theme.bone.opacity(0.7))
                    .padding(.top, 2 * u)
                    .transition(.opacity)
            }
        }
    }

    // The hour on the day itself, the date on any other, as the feed says it.
    private static func since(_ at: Date) -> String {
        Calendar.current.isDateInToday(at)
            ? at.formatted(date: .omitted, time: .shortened)
            : at.formatted(.dateTime.month(.abbreviated).day())
    }

    private func letter(_ line: HouseClient.Mail.Line) -> some View {
        VStack(alignment: .leading, spacing: 2 * u) {
            (Text(line.who.plainDashes)
                .foregroundStyle(Theme.bone.opacity(0.8))
             + Text(line.at.map { "   " + Self.when($0) } ?? "")
                .foregroundStyle(Theme.giltOnArt))
                .font(.system(size: 10 * u, design: .serif).smallCaps())
                .tracking(0.6)
                .lineLimit(1)
            Text(line.subject.plainDashes)
                .font(.system(size: 13 * u, design: .serif))
                .foregroundStyle(Theme.bone)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // When a letter came: the hour today, then the day's name in the week,
    // then the date.
    private static func when(_ at: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(at) { return at.formatted(date: .omitted, time: .shortened) }
        if calendar.isDateInYesterday(at) { return "yesterday" }
        if let days = calendar.dateComponents([.day], from: at, to: .now).day, days < 7 {
            return at.formatted(.dateTime.weekday(.abbreviated))
        }
        return at.formatted(.dateTime.month(.abbreviated).day())
    }

    // The first few things in order, whole days where they fit.
    private static func cut(_ shelves: [BoardSection], most: Int) -> [BoardSection] {
        var room = most
        var kept: [BoardSection] = []
        for shelf in shelves where room > 0 {
            let items = Array(shelf.items.prefix(room))
            room -= items.count
            kept.append(BoardSection(title: shelf.title, items: items, named: shelf.named))
        }
        return kept
    }
}

extension BoardSection {
    // The wall's week: Today and each day left in it, Later left to the phone.
    static func week(_ sections: [BoardSection]) -> [BoardSection] {
        shelves(sections, without: []).filter { $0.named }
    }
}

extension BoardItem {
    // A thing's own key on the wall, the same across reads of the board.
    var key: String { (date ?? "") + "|" + text }
}

// How the wall letters its work, the house's setting, not the Mac's (Prab,
// 2026-09-27 18:05): none at all; basic, the title and the artist and year,
// small; detailed, the medium, the credit and the museum as well. Carried on
// each work the house hangs, so a change shows at the next turn; a work from
// the shelf takes the word of the last one hung, basic before any.
enum WallLetters {
    case off, basic, detailed

    init(_ word: String?) {
        switch word?.lowercased() {
        case "off": self = .off
        case "detailed": self = .detailed
        default: self = .basic
        }
    }

    @MainActor static func of(_ gallery: Gallery) -> WallLetters { WallLetters(word(gallery)) }

    // The house's word, nil when it has said none. `--letters WORD` is the
    // house's eyes' own, to see each lettering.
    @MainActor static func word(_ gallery: Gallery) -> String? {
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--letters"), i + 1 < args.count { return args[i + 1] }
        return gallery.painting?.label ?? gallery.hung.last?.label
    }

    // `--step wall`: the eyes open on the wall whatever the house's word.
    static var onWall: Bool {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "--step"), i + 1 < args.count else { return false }
        return args[i + 1] == "wall"
    }
}

// The label's lettering, at the Linux wall's scale (the house, 2026-09-27:
// the title 14 and the rest 10 at 1080 high, a 3.5 percent margin), so the
// two walls letter alike. Home lays it unseen in its foot as well, so the
// wall keeps the label's room and its hairline stands above it, never through.
struct WallLettering: View {
    let painting: HouseClient.Painting
    var letters: WallLetters = .basic
    // One point of a 1080 high wall, on this screen.
    static var unit: CGFloat { UIScreen.main.bounds.height / 1080 }
    // From the screen's bottom right corner.
    static var trailing: CGFloat { UIScreen.main.bounds.height * 0.035 }
    static var bottom: CGFloat { UIScreen.main.bounds.height * 0.035 }
    private var titleSize: CGFloat { 14 * Self.unit }
    private var restSize: CGFloat { 10 * Self.unit }

    var body: some View {
        switch letters {
        case .off: EmptyView()
        case .basic: basic
        case .detailed: detailed
        }
    }

    private var title: String { (painting.title ?? "").plainDashes }
    private var artist: String { (painting.artist ?? "").plainDashes }
    private var year: String { (painting.year ?? "").plainDashes }

    // The title in italic, the artist and the year under it, small.
    private var basic: some View {
        VStack(alignment: .trailing, spacing: 2 * Self.unit) {
            Text(title)
                .font(.system(size: titleSize, design: .serif).italic())
                .foregroundStyle(Theme.bone)
            if !artist.isEmpty || !year.isEmpty {
                (Text(artist).foregroundStyle(Theme.bone.opacity(0.88))
                 + Text(!artist.isEmpty && !year.isEmpty ? ", " : "").foregroundStyle(Theme.bone.opacity(0.88))
                 + Text(year).foregroundStyle(Theme.giltOnArt))
                    .font(.system(size: restSize, design: .serif))
            }
        }
        .multilineTextAlignment(.trailing)
        .frame(maxWidth: UIScreen.main.bounds.width * 0.22, alignment: .trailing)
    }

    // The museum's full card: title, artist, the year in gilt, the medium,
    // the credit and the museum, wrapped under 28 percent of the wall.
    private var detailed: some View {
        VStack(alignment: .trailing, spacing: 2 * Self.unit) {
            Text(title)
                .font(.system(size: titleSize, design: .serif).italic())
                .foregroundStyle(Theme.bone)
            if !artist.isEmpty {
                Text(artist)
                    .font(.system(size: restSize, design: .serif))
                    .foregroundStyle(Theme.bone.opacity(0.9))
            }
            if !year.isEmpty {
                Text(year)
                    .font(.system(size: restSize, design: .serif).smallCaps())
                    .tracking(0.6)
                    .foregroundStyle(Theme.giltOnArt)
            }
            if let medium = painting.medium, !medium.isEmpty {
                Text(medium.plainDashes)
                    .font(.system(size: restSize, design: .serif))
                    .foregroundStyle(Theme.bone.opacity(0.78))
                    .padding(.top, 3 * Self.unit)
            }
            if let credit = painting.credit, !credit.isEmpty {
                Text(credit.plainDashes)
                    .font(.system(size: restSize, design: .serif))
                    .foregroundStyle(Theme.bone.opacity(0.66))
            }
            if let museum {
                Text(museum)
                    .font(.system(size: restSize, design: .serif).smallCaps())
                    .tracking(0.8)
                    .foregroundStyle(Theme.bone.opacity(0.66))
            }
        }
        .multilineTextAlignment(.trailing)
        .frame(maxWidth: UIScreen.main.bounds.width * 0.28, alignment: .trailing)
    }

    // The museum by its name, only when the credit does not already say it.
    private var museum: String? {
        guard let source = painting.source?.trimmingCharacters(in: .whitespaces),
              source.contains(" "), !(painting.credit ?? "").localizedCaseInsensitiveContains(source) else { return nil }
        return source.plainDashes
    }
}

extension HouseClient.Mail {
    // An invented Imbox for the eyes, its lines the shape of real ones.
    static var staged: HouseClient.Mail {
        func ago(_ hours: Double) -> Date { .now.addingTimeInterval(-hours * 3600) }
        return HouseClient.Mail(mail: [
            .init(id: "1", who: "The reading group", subject: "Next month's book, and a new room for the meeting", at: ago(1)),
            .init(id: "2", who: "An old friend", subject: "Photos from the hike", at: ago(5)),
            .init(id: "3", who: "The garden club", subject: "Seed swap on Saturday morning", at: ago(30)),
            .init(id: "4", who: "A cousin abroad", subject: "We land on the twelfth, can we stay two nights?", at: ago(80)),
        ], count: 6)
    }
}

// The wall's frame: the one painting under everything, the wall's layers
// over it, and the painting alone, where a click steps through the label's
// letterings (Prab, 2026-09-27 18:18: bare, then the basic label, then the
// detailed one, then the wall again). The wall turns on its own at the pace
// set in its menu, each turn a fresh work from the house.
struct WallRoot: View {
    @StateObject private var gallery = Gallery()
    @Environment(\.scenePhase) private var phase
    @State private var alone = WallRoot.eyes?.hasPrefix("alone") == true
    // A pinch on the painting alone: how far in, and from where.
    @GestureState(resetTransaction: Transaction(animation: .smooth)) private var pinch = Pinch()
    @State private var turned = 0
    // What the last hold on the painting alone came to, said for a moment.
    @State private var foot: Foot?
    @State private var footSaid = 0
    @AppStorage(WallPace.key) private var paceMinutes = WallPace.standard
    // The lettering the clicks on the painting alone have chosen, over the
    // house's word until the next open; nil on the wall.
    @State private var handLetters: WallLetters?
    // Whether the opening step, the house's word, has been taken.
    @State private var opened = false

    private struct Foot: Equatable {
        let words: String
        let gilt: Bool
    }

    private struct Pinch: Equatable {
        var zoom: CGFloat = 1
        var anchor: UnitPoint = .center
    }

    var body: some View {
        hung
            .onChange(of: phase, initial: true) { _, now in
                if now == .active { Taps.shared.begin("app") } else if now == .background { Taps.shared.leave() }
            }
            .onChange(of: alone) { _, now in
                if now { Taps.shared.begin("painting.alone", id: gallery.painting?.id) } else { Taps.shared.end("painting.alone") }
            }
            .tint(Theme.giltOnArt)
            .environmentObject(gallery)
            .task { await gallery.load() }
            .task(id: WallPace.Turn(minutes: paceMinutes, turned: turned)) { await turnWall() }
            .task { await clicks() }
    }

    // Apart from the body, so the compiler reads each half in time.
    private var hung: some View {
        pages
            // On the wall the label never leaves: only the rest of the wall does.
            .overlay { WallLabel(letters: alone ? handLetters ?? WallLetters.of(gallery) : WallLetters.of(gallery)) }
            // The wall opens on the step the house's word names: off, the
            // painting alone and bare; basic or detailed, alone and so lettered.
            // A house that has said nothing opens on the wall.
            .onChange(of: gallery.painting?.key, initial: true) { _, key in
                guard !opened, key != nil else { return }
                opened = true
                guard !WallLetters.onWall, let word = WallLetters.word(gallery) else { return }
                handLetters = WallLetters(word)
                alone = true
            }
            // Onto the painting alone from the wall, bare first.
            .onChange(of: alone) { _, now in if now && handLetters == nil { handLetters = .off } }
            .overlay { keptLine }
            .persistentSystemOverlays(alone ? .hidden : .automatic)
            .background { Painting(zoom: pinch.zoom, anchor: pinch.anchor) }
            .environment(\.paintingAlone, $alone)
    }

    private var pages: some View {
        WallHome()
            .opacity(alone ? 0 : 1)
            .allowsHitTesting(!alone)
            .overlay { aloneLayer }
    }

    @ViewBuilder private var aloneLayer: some View {
        if alone { looking }
    }

    private func turnWall() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(WallPace.seconds(paceMinutes)))
            guard !Task.isCancelled else { return }
            await gallery.turnWall()
        }
    }

    // For the house's eyes: `--clicks S` clicks the art every S seconds, the
    // way his hand would, round the four steps.
    private func clicks() async {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "--clicks"), i + 1 < args.count,
              let every = Double(args[i + 1]), every > 0 else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(every))
            if alone { click() } else { withAnimation(.smooth) { alone = true } }
            print("wall-step", alone ? "\(handLetters ?? .off)" : "wall")
            fflush(stdout)
        }
    }

    // The painting alone: a pinch looks closer, a swipe walks the works the
    // wall has hung, a press and hold keeps the work, a click steps.
    private var looking: some View {
        Color.clear
            .contentShape(Rectangle())
            .ignoresSafeArea()
            .onLongPressGesture(minimumDuration: 0.6, maximumDistance: 12) { keep() }
            .onTapGesture { click() }
            .gesture(
                MagnifyGesture()
                    .updating($pinch) { value, state, _ in
                        if state.zoom == 1 { state.anchor = value.startAnchor }
                        state.zoom = min(max(value.magnification, 1), 4)
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        let dx = value.translation.width
                        guard pinch.zoom == 1, abs(dx) > 60, abs(dx) > abs(value.translation.height) * 1.5 else { return }
                        walk(dx > 0 ? -1 : 1)
                    }
            )
            .accessibilityElement()
            .accessibilityLabel(gallery.painting?.title ?? "The painting")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { back() }
            .accessibilityAction(named: "Keep this painting") { keep() }
    }

    // The hold's answer in the screen's foot, gilt when kept, saffron when
    // not, gone after a few seconds. Never on the painting itself.
    private var keptLine: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if let line = foot {
                Text(line.words)
                    .font(Theme.label(.caption))
                    .tracking(1)
                    .foregroundStyle(line.gilt ? Theme.giltOnArt : Theme.saffron)
                    .lineLimit(1)
                    .shadow(color: .black.opacity(0.7), radius: 4)
                    .padding(.bottom, 12)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func keep() {
        Task {
            let answer = await gallery.keep()
            if case .kept = answer { Taps.shared.note("painting.keep", id: gallery.painting?.id) }
            let line: Foot = switch answer {
            case .kept: Foot(words: "Kept, in the baithak", gilt: true)
            case .already: Foot(words: "Already in the baithak", gilt: true)
            case .noDoor: Foot(words: "The house cannot keep it yet", gilt: false)
            case .unheard: Foot(words: "The house is not answering", gilt: false)
            }
            withAnimation(.smooth) { foot = line }
            footSaid += 1
            let shown = footSaid
            try? await Task.sleep(for: .seconds(3.5))
            if footSaid == shown { withAnimation(.smooth) { foot = nil } }
        }
    }

    private func walk(_ by: Int) {
        Task {
            if await gallery.turn(by) {
                turned += 1
                return
            }
            // Past the newest work the wall has hung, the house's next.
            if by > 0, await gallery.turnWall() { turned += 1 }
        }
    }

    private func click() {
        switch handLetters ?? WallLetters.of(gallery) {
        case .off: withAnimation(.smooth) { handLetters = .basic }
        case .basic: withAnimation(.smooth) { handLetters = .detailed }
        case .detailed: back()
        }
    }

    private func back() {
        withAnimation(.smooth) {
            alone = false
            handLetters = nil
        }
    }

    // For the house's eyes: `--open alone` opens on the painting alone,
    // `--open day` letters an invented week in the column.
    static var eyes: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "--open"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
}

// The wall at rest: the date and the day's one line at its foot, the week's
// column and the Imbox down its right side. A click on the bare picture puts
// the wall away and leaves the painting alone. It reads the board every
// minute while it is in view, and rests while the window is hidden.
struct WallHome: View {
    @EnvironmentObject private var gallery: Gallery
    @Environment(\.paintingAlone) private var alone
    @Environment(\.scenePhase) private var phase
    @ObservedObject private var mirror = MirrorStore.shared
    @State private var titles: [String: BoardItem.Short] = [:]
    // The board as last read, so a minute's read that finds it unchanged
    // moves nothing on the wall; and its days, the wall's column.
    @State private var boardText: String?
    @State private var week: [BoardSection] = []
    // His Imbox, the wall's second column; nil while the house has no door.
    @State private var mail: HouseClient.Mail?
    @State private var mailHeard: Date?
    @State private var mailQuiet = false
    @State private var today = Date.now

    var body: some View {
        foot
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .background {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(.smooth) { alone.wrappedValue = true } }
            }
            .background { PaintedGround(head: 110, foot: UIScreen.main.bounds.height * 0.45, footShade: 0.82) }
            .overlay(alignment: .topTrailing) {
                WallBoard(shelves: week, titles: titles, mail: mail, quietSince: mailQuiet ? mailHeard : nil)
            }
            .environment(\.colorScheme, .dark)
            .task { await refresh() }
            .task(id: phase == .active) {
                guard phase == .active, WallRoot.eyes != "day" else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(Self.pollSeconds))
                    guard !Task.isCancelled else { return }
                    await poll()
                }
            }
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(today.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.system(.title2, design: .serif).weight(.medium).smallCaps())
                .tracking(0.4)
                .foregroundStyle(Theme.bone)
            if let line = mirror.mirror?.line {
                VStack(alignment: .leading, spacing: 3) {
                    Text(line.kicker.plainDashes)
                        .font(Theme.label(.caption2))
                        .tracking(1)
                        .foregroundStyle(Theme.giltOnArt)
                    Text(line.text.plainDashes)
                        .font(.system(.callout, design: .serif).italic())
                        .foregroundStyle(Theme.bone.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.4, alignment: .leading)
        .padding(.leading, WallLettering.trailing)
        .padding(.bottom, WallLettering.bottom)
        .allowsHitTesting(false)
    }

    private func refresh() async {
        today = .now
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let house = HouseClient(baseAddress: address)
        Task { await MirrorStore.shared.read() }
        async let board = try? house.board()
        async let short = try? house.titles()
        let (b, s) = await (board, short)
        if let s { titles = s }
        if let b, WallRoot.eyes != "empty" { take(b) }
        await readMail(house)
        // For the house's eyes: `--open day` letters an invented week, and
        // an invented Imbox under it; `--mail-quiet` as if the house had
        // last answered two hours ago.
        if WallRoot.eyes == "day" {
            week = BoardSection.week([BoardSection(title: "", items: BoardItem.stagedDay + BoardItem.stagedWeek)])
            mail = HouseClient.Mail.staged
            if ProcessInfo.processInfo.arguments.contains("--mail-quiet") {
                (mailHeard, mailQuiet) = (.now.addingTimeInterval(-2 * 3600), true)
            }
        }
    }

    // Only a changed board is taken, so the wall stays still through a
    // minute's read that finds nothing new.
    private func take(_ board: String) {
        guard board != boardText else { return }
        boardText = board
        withAnimation(.easeInOut(duration: 1.2)) { week = BoardSection.week(BoardParser.parse(board)) }
    }

    // `--poll S` is the house's eyes' own pace, each read said on standard
    // output so a look can count them.
    private static var pollSeconds: Double {
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--poll"), i + 1 < args.count, let s = Double(args[i + 1]), s > 0 { return s }
        return 60
    }

    private func poll() async {
        today = .now
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let house = HouseClient(baseAddress: address)
        async let board = try? house.board()
        async let short = try? house.titles()
        let (b, s) = await (board, short)
        let was = boardText
        if let s, s != titles { withAnimation(.easeInOut(duration: 1.2)) { titles = s } }
        if let b, WallRoot.eyes != "empty" { take(b) }
        let mailWas = mail
        await readMail(house)
        print("wall-poll", b == nil ? "unheard" : was == boardText ? "same" : "changed",
              "mail", mail == nil ? "none" : mailQuiet ? "quiet" : mailWas == mail ? "same" : "changed")
        fflush(stdout)
    }

    // The Imbox, read with the board; taken only when it changed. A house
    // without the door, or one gone quiet, leaves the column as it stood or
    // away. Quiet past a few minutes' reads, the column says since when.
    private func readMail(_ house: HouseClient) async {
        guard WallRoot.eyes != "day" else { return }
        do {
            let read = try await house.mail()
            mailHeard = .now
            if mailQuiet { withAnimation(.easeInOut(duration: 1.2)) { mailQuiet = false } }
            guard read != mail else { return }
            withAnimation(.easeInOut(duration: 1.2)) { mail = read }
        } catch HouseError.noDoor {
            if mail != nil { withAnimation(.easeInOut(duration: 1.2)) { mail = nil } }
        } catch {
            guard mail != nil, let heard = mailHeard, !mailQuiet,
                  Date.now.timeIntervalSince(heard) > 150 else { return }
            withAnimation(.easeInOut(duration: 1.2)) { mailQuiet = true }
        }
    }
}
#endif

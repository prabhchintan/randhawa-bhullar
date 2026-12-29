#if !targetEnvironment(macCatalyst)
import SwiftUI
import UserNotifications

// The house's word when the app is shut (Prab, 2026-12-27; chunk F): Apple
// push, nothing made on the phone. LETTER opens the letter it names
// (`issue`); BOARD opens the thing it names (`row`, the line as the board
// prints it), with Done, Tonight and Tomorrow on the lock screen, told to
// the house in the background. From 2026-12-29 two more, each with an `id`:
// WORD, one plain line (a wake word) that opens Home, and SIGNIN, a sign-in
// to check, with Me and Not me. The words are the house's, shown as sent.
// Asked for once, on the way home from a letter, never on a first frame.
// The contract the house sends by is in SPRINT.md, under F.
@MainActor final class Push: NSObject, ObservableObject {
    static let shared = Push()

    enum Kind: String { case letter = "LETTER", board = "BOARD", word = "WORD", signin = "SIGNIN" }
    enum Allowed { case unasked, off, on }
    // Where a tapped notice leads; Home follows it and lets it go.
    enum Asked: Equatable { case letter(Int), board(String) }

    @Published private(set) var allowed: Allowed = .unasked
    @Published var asked: Asked?

    private static let doneAct = "DONE"
    private static let actsKey = "push.acts.waiting"
    private static let waitingKey = "push.done.waiting"
    private static let heardKey = "push.token.heard"
    private let center = UNUserNotificationCenter.current()
    private let defaults = UserDefaults.standard
    private var token: String?
    private var telling = false
    // Things marked done that the house has not heard, each with its time.
    private var waiting: [String: Date]
    private var sending: Set<String> = []
    // Buttons pressed that the house has not heard, oldest first.
    private var unheard: [[String: String]]
    private var pressing = false

    // The house's eyes are never asked and never registered, but for the
    // walk's own look at this (`--push`).
    private static let args = ProcessInfo.processInfo.arguments
    private static let quiet = args.contains("--house") && !args.contains("--push")

    private override init() {
        waiting = defaults.dictionary(forKey: Self.waitingKey) as? [String: Date] ?? [:]
        unheard = defaults.array(forKey: Self.actsKey) as? [[String: String]] ?? []
        super.init()
        center.delegate = self
        let done = UNNotificationAction(identifier: Self.doneAct, title: "Done", options: [])
        let tonight = UNNotificationAction(identifier: "TONIGHT", title: "Tonight", options: [])
        let tomorrow = UNNotificationAction(identifier: "TOMORROW", title: "Tomorrow", options: [])
        let me = UNNotificationAction(identifier: "ME", title: "Me", options: [])
        // Not me is his alarm: the phone is unlocked first, so a pocket cannot raise it.
        let notMe = UNNotificationAction(identifier: "NOTME", title: "Not me", options: [.authenticationRequired, .destructive])
        center.setNotificationCategories([
            UNNotificationCategory(identifier: Kind.letter.rawValue, actions: [], intentIdentifiers: []),
            UNNotificationCategory(identifier: Kind.board.rawValue, actions: [done, tonight, tomorrow], intentIdentifiers: []),
            UNNotificationCategory(identifier: Kind.word.rawValue, actions: [], intentIdentifiers: []),
            UNNotificationCategory(identifier: Kind.signin.rawValue, actions: [me, notMe], intentIdentifiers: []),
        ])
    }

    // At the front: whether he allows it now, the phone's token asked for
    // again (it may change), and whatever the house has not heard.
    func freshen() async {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: allowed = .unasked
        case .denied: allowed = .off
        default: allowed = .on
        }
        if allowed == .on, !Self.quiet {
            UIApplication.shared.registerForRemoteNotifications()
            await tellToken()
        }
        await flush()
        await press()
    }

    // The one ask. The system shows it once in the app's life; after that
    // the answer is changed in the phone's own Settings.
    func ask() async {
        guard !Self.quiet, await center.notificationSettings().authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .badge, .sound])
        await freshen()
        count()
    }

    // MARK: The token

    func came(_ data: Data) {
        token = data.map { String(format: "%02x", $0) }.joined()
        Task { await tellToken() }
    }

    private struct TokenBody: Encodable {
        let token: String
        let env: String
        let build: Int
    }

    // Told when it is new to the house: a new token, a new build, or a house
    // at another address. A house with no such door yet is asked again the
    // next time the app comes to the front, and nothing is said of it.
    private func tellToken() async {
        guard !telling, let token, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let signed = Bundle.main.object(forInfoDictionaryKey: "ChintanPush") as? String
        let body = TokenBody(token: token, env: signed == "production" ? "production" : "sandbox", build: Int(Taps.build) ?? 0)
        let mark = [body.token, body.env, String(body.build), address].joined(separator: "|")
        guard defaults.string(forKey: Self.heardKey) != mark, let data = try? JSONEncoder().encode(body) else { return }
        telling = true
        defer { telling = false }
        if await HouseClient(baseAddress: address).pushToken(data) == .heard { defaults.set(mark, forKey: Self.heardKey) }
    }

    // MARK: Done

    // A thing marked done, from the lock screen or its own sheet, by the
    // road the wall's Done takes. Unheard, it waits on the phone and goes
    // with the next opening or wake; refused, it is let go.
    @discardableResult
    func done(_ row: String) async -> HouseClient.Told {
        guard sending.insert(row).inserted else { return .unheard }
        defer { sending.remove(row) }
        if waiting[row] == nil {
            waiting[row] = .now
            defaults.set(waiting, forKey: Self.waitingKey)
        }
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty else { return .unheard }
        let told = await HouseClient(baseAddress: address).markDone(row)
        guard told != .unheard else { return told }
        waiting[row] = nil
        defaults.set(waiting, forKey: Self.waitingKey)
        if told == .heard {
            await clear { $0 == .board && $1["row"] as? String == row }
            // Home and the badge follow, on a moment of the app's own.
            let pass = UIApplication.shared.beginBackgroundTask(withName: "push.home")
            Task {
                await HomeStore.shared.read()
                count()
                UIApplication.shared.endBackgroundTask(pass)
            }
        }
        return told
    }

    // What waits goes, oldest first; past two days it is let go, the board
    // having long said its own mind.
    func flush() async {
        for (row, at) in waiting.sorted(by: { $0.value < $1.value }) {
            if Date.now.timeIntervalSince(at) > 2 * 86400 {
                waiting[row] = nil
                defaults.set(waiting, forKey: Self.waitingKey)
            } else if await done(row) == .unheard {
                return
            }
        }
    }

    // MARK: The other buttons

    // A button other than Done: kept on the phone first, then told to the
    // house, so one pressed off the tailnet goes with the next opening.
    func pressed(_ body: [String: String]) async {
        unheard.append(body)
        defaults.set(unheard, forKey: Self.actsKey)
        await press()
    }

    // What waits goes, oldest first; an act the house refuses is let go, and
    // one it cannot hear stops the line until the next opening.
    private func press() async {
        guard !pressing, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        pressing = true
        defer { pressing = false }
        while let first = unheard.first {
            let told = await HouseClient(baseAddress: address).pushAct(first)
            if told == .unheard { return }
            unheard.removeFirst()
            defaults.set(unheard, forKey: Self.actsKey)
            if told == .heard, first["kind"] == Kind.board.rawValue, let row = first["row"] {
                await clear { $0 == .board && $1["row"] as? String == row }
                await HomeStore.shared.read()
                count()
            }
        }
    }

    // MARK: The badge

    // One for a letter he has not opened, one when a thing is past its day.
    // Set from what the house last said, never from words kept from a day
    // when it did not answer, so a count the house pushed is not undone.
    func count() {
        guard HomeStore.shared.reached, HomeStore.shared.readAt != .distantPast,
              let rows = HomeStore.shared.body?.rows else { return }
        let unread = rows.contains { $0.key == "letter" && ($0.issue ?? 0) > LetterStore.shared.opened }
        let late = rows.contains(where: \.late)
        center.setBadgeCount((unread ? 1 : 0) + (late ? 1 : 0))
    }

    // A letter opened takes its notice, and any older one's, off the phone.
    func opened(_ issue: Int) {
        count()
        Task { await clear { $0 == .letter && (Self.number($1["issue"]) ?? .max) <= issue } }
    }

    private func clear(_ gone: (Kind, [AnyHashable: Any]) -> Bool) async {
        let ids = await center.deliveredNotifications().filter { notice in
            guard let kind = Kind(rawValue: notice.request.content.categoryIdentifier) else { return false }
            return gone(kind, notice.request.content.userInfo)
        }.map(\.request.identifier)
        if !ids.isEmpty { center.removeDeliveredNotifications(withIdentifiers: ids) }
    }

    nonisolated private static func number(_ any: Any?) -> Int? { any as? Int ?? (any as? String).flatMap(Int.init) }

    // Where a notice leads, or nil when it leads only to Home (a word, a
    // sign-in) or is none of the house's kinds.
    nonisolated private static func named(_ content: UNNotificationContent) -> Asked? {
        switch Kind(rawValue: content.categoryIdentifier) {
        case .letter: return number(content.userInfo["issue"]).map(Asked.letter)
        case .board: return (content.userInfo["row"] as? String).flatMap { $0.isEmpty ? nil : .board($0) }
        case .word, .signin, nil: return nil
        }
    }

    // Whether a notice is one of the house's kinds and whole: shown while the app is open.
    nonisolated private static func ours(_ content: UNNotificationContent) -> Bool {
        switch Kind(rawValue: content.categoryIdentifier) {
        case .letter, .board: return named(content) != nil
        case .word, .signin: return !((content.userInfo["id"] as? String) ?? "").isEmpty
        case nil: return false
        }
    }

    // A button's word for the house: the kind, the act, and the row or the id the notice carried.
    nonisolated private static func body(_ content: UNNotificationContent, _ act: String) -> [String: String]? {
        guard let kind = Kind(rawValue: content.categoryIdentifier) else { return nil }
        switch kind {
        case .board:
            guard let row = content.userInfo["row"] as? String, !row.isEmpty, act == "TONIGHT" || act == "TOMORROW" else { return nil }
            return ["kind": kind.rawValue, "act": act, "row": row]
        case .signin:
            guard let id = content.userInfo["id"] as? String, !id.isEmpty, act == "ME" || act == "NOTME" else { return nil }
            return ["kind": kind.rawValue, "act": act, "id": id]
        case .letter, .word:
            return nil
        }
    }
}

extension Push: UNUserNotificationCenterDelegate {
    // The app in his hand: the notice is shown as sent, and Home reads again
    // so its row is there. Another kind is not shown.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                            withCompletionHandler show: @escaping (UNNotificationPresentationOptions) -> Void) {
        let ours = Self.ours(notification.request.content)
        show(ours ? [.banner, .list, .sound, .badge] : [])
        if ours { Task { @MainActor in await HomeStore.shared.read() } }
    }

    // A tap leads to the thing named; Done never opens the app. The system
    // is told it is over on the main thread, as it asks.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                            withCompletionHandler over: @escaping () -> Void) {
        let named = Self.named(response.notification.request.content)
        let act = response.actionIdentifier
        let pressed = Self.body(response.notification.request.content, act)
        Task { @MainActor in
            if case .board(let row) = named, act == Self.doneAct {
                await self.done(row)
            } else if let pressed {
                await self.pressed(pressed)
            } else if act == UNNotificationDefaultActionIdentifier, let named {
                self.asked = named
            }
            over()
        }
    }
}

// The one thing only an app delegate hears: the token Apple gave the phone.
final class PhoneDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Push.shared.came(deviceToken)
    }
}

// Settings' one line: on or off, and the way to change it, which is the
// phone's own page once he has been asked.
struct NoticesSection: View {
    @ObservedObject private var push = Push.shared
    @Environment(\.openURL) private var openURL

    var body: some View {
        SettingsRoom("Notifications") {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    words
                    Spacer(minLength: 8)
                    way
                }
                VStack(alignment: .leading, spacing: 8) {
                    words
                    way
                }
            }
        }
        .task { await push.freshen() }
    }

    private var words: some View {
        Text(push.allowed == .on ? "On" : "Off")
            .font(.system(.body, design: .serif))
            .foregroundStyle(Theme.ink)
            .fixedSize()
            .accessibilityLabel(push.allowed == .on ? "Notifications are on, for the letter and the board" : "Notifications are off")
            .accessibilityIdentifier("notices")
    }

    private var way: some View {
        SettingsAction(push.allowed == .unasked ? "Turn on" : "Change", quiet: push.allowed == .on) {
            if push.allowed == .unasked {
                Task { await push.ask() }
            } else if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                openURL(url)
            }
        }
        .accessibilityHint(push.allowed == .unasked ? "" : "Opens the phone's Settings")
    }
}

// One thing off the board, opened from its notice: when it falls, the thing,
// its reasons, and Done. Set from the words the notice carried, so it stands
// at once; the board is read behind it, and a thing no longer there says so.
struct ThingView: View {
    struct Thing: Identifiable, Equatable {
        let row: String
        var id: String { row }
    }

    let thing: Thing
    @Environment(\.dismiss) private var dismiss
    @State private var said: String?
    @State private var over = false
    @State private var sending = false
    @State private var tall: CGFloat = 260

    private var item: BoardItem {
        BoardParser.parse("- [ ] " + thing.row).first?.items.first ?? BoardItem(text: thing.row, date: nil, done: false, line: thing.row)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(falls.uppercased())
                    .font(.system(.caption2, design: .serif).weight(.semibold))
                    .tracking(1.4)
                    .foregroundStyle(Theme.gilt)
                Text(item.gist.plainDashes)
                    .font(.system(.title2, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("thing")
                if let reasons {
                    Text(reasons.plainDashes)
                        .font(.system(.body, design: .serif))
                        .foregroundStyle(Theme.ink.opacity(0.78))
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
                Rectangle()
                    .fill(Theme.gilt.opacity(0.32))
                    .frame(height: 0.5)
                    .padding(.vertical, 18)
                    .accessibilityHidden(true)
                if let said {
                    Text(said)
                        .font(.system(.body, design: .serif).italic())
                        .foregroundStyle(Theme.ink.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("thing said")
                }
                if !over {
                    SettingsActions {
                        SettingsAction("Done", run: done)
                            .disabled(sending)
                            .accessibilityIdentifier("thing done")
                        SettingsAction("Not yet", quiet: true) { dismiss() }
                            .accessibilityIdentifier("thing close")
                    }
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 34)
            .padding(.bottom, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tall = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(min(tall, UIScreen.main.bounds.height * 0.85))])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.plaque)
        .task { await look() }
    }

    // The words after the thing itself, their joining mark taken off.
    private var reasons: String? {
        var rest = String(item.text.dropFirst(item.gist.count)).trimmingCharacters(in: CharacterSet(charactersIn: " ,;:"))
        if rest.hasPrefix("("), rest.hasSuffix(")") { rest = String(rest.dropFirst().dropLast()) }
        return rest.isEmpty ? nil : rest.prefix(1).uppercased() + rest.dropFirst()
    }

    private var falls: String {
        guard let day = item.day else { return "On the board" }
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: day).day ?? 0
        switch days {
        case 0: return "Due today"
        case 1: return "Due tomorrow"
        case 2..<7: return "Due " + day.formatted(.dateTime.weekday(.wide))
        case -6 ..< 0: return "Past due, since " + day.formatted(.dateTime.weekday(.wide))
        default: return (days < 0 ? "Past due, since " : "Due ") + day.formatted(.dateTime.month(.wide).day())
        }
    }

    private func look() async {
        guard let address = Keychain.loadHouseAddress(), !address.isEmpty,
              let text = try? await HouseClient(baseAddress: address).board(), !over, !sending else { return }
        let open = BoardParser.parse(text).flatMap(\.items).filter { !$0.done }.map(\.line)
        guard !open.contains(thing.row) else { return }
        withAnimation(.smooth) {
            said = "No longer on the board."
            over = true
        }
    }

    private func done() {
        sending = true
        Task {
            let told = await Push.shared.done(thing.row)
            Haptic.said(told == .heard)
            withAnimation(.smooth) {
                switch told {
                case .heard: said = "Done."
                case .unheard: said = "Kept on the phone; the house hears it next."
                case .refused: said = "The house did not take it; it is still on the board."
                }
                over = told != .refused
            }
            sending = false
            guard told == .heard else { return }
            try? await Task.sleep(for: .seconds(1.1))
            dismiss()
        }
    }
}
#endif

import SwiftUI

// His marks (Prab, 2026-11-21 13:01: "more of something or less of something
// or upvote or downvote or bookmark ... capture my feedback and incorporate
// it in your cycles"). One small row under a thing: more and keep in plain
// words, and behind a hold, less and a few words of his own (433 more
// against 2 less by 2026-12-25, so less stepped back). The house never asks
// for a mark; the row is there when he wants it. What he marked is held on the phone so the row shows it,
// and told to the house (POST /v1/mark); a mark the house did not hear waits
// and goes with the next.
@MainActor final class Marks: ObservableObject {
    static let shared = Marks()

    @Published private(set) var held: Set<String>
    private var waiting: [Data]

    private static let heldKey = "marks.held"
    private static let waitingKey = "marks.waiting"
    // The house's eyes leave no marks.
    private static let quiet = ProcessInfo.processInfo.arguments.contains("--house")

    private init() {
        held = Set(UserDefaults.standard.stringArray(forKey: Self.heldKey) ?? [])
        waiting = (UserDefaults.standard.array(forKey: Self.waitingKey) as? [Data]) ?? []
    }

    private static func key(_ surface: String, _ thing: String, _ mark: String) -> String { surface + "\u{1F}" + thing + "\u{1F}" + mark }

    func has(_ surface: String, _ thing: String, _ mark: String) -> Bool { held.contains(Self.key(surface, thing, mark)) }

    private struct Body: Encodable {
        let surface: String
        let thing: String
        let mark: String
        let on: Bool
        let title: String
        let words: String
        let url: String
    }

    // More and less are one dial: the one put on takes the other off.
    func toggle(_ surface: String, _ thing: String, _ mark: String, title: String, url: String = "") {
        let k = Self.key(surface, thing, mark)
        let on = !held.contains(k)
        // The other end of the dial comes off only when it was on: a plain
        // "more" once reached the house as three rows, two of them "less off".
        var off: String?
        if on {
            held.insert(k)
            let other = mark == "more" ? "less" : mark == "less" ? "more" : ""
            if !other.isEmpty, held.remove(Self.key(surface, thing, other)) != nil { off = other }
        } else {
            held.remove(k)
        }
        // A year of marks is a few hundred keys; the oldest are let go past that.
        UserDefaults.standard.set(Array(held.prefix(2000)), forKey: Self.heldKey)
        if let off { send(Body(surface: surface, thing: thing, mark: off, on: false, title: title, words: "", url: "")) }
        send(Body(surface: surface, thing: thing, mark: mark, on: on, title: title, words: "", url: url))
    }

    // A mark told at once and its answer awaited, for a gesture that must say
    // what came of it (the like on the painting alone). Held only once the
    // house has heard, so the phone never shows a mark the house lacks.
    // `staged` answers as the house would, unasked, for the house's own eyes.
    func tell(_ surface: String, _ thing: String, _ mark: String, on: Bool, title: String, staged: Bool = false) async -> HouseClient.Told {
        if !staged {
            guard !Self.quiet, let address = Keychain.loadHouseAddress(), !address.isEmpty,
                  let data = try? JSONEncoder().encode(Body(surface: surface, thing: thing, mark: mark, on: on, title: title, words: "", url: ""))
            else { return .unheard }
            let told = await HouseClient(baseAddress: address).mark(data)
            guard told == .heard else { return told }
        }
        let k = Self.key(surface, thing, mark)
        if on { held.insert(k) } else { held.remove(k) }
        if on, mark == "more" { held.remove(Self.key(surface, thing, "less")) }
        if on, mark == "less" { held.remove(Self.key(surface, thing, "more")) }
        UserDefaults.standard.set(Array(held.prefix(2000)), forKey: Self.heldKey)
        return .heard
    }

    // A mark the house already has by another door (a painting kept through
    // the shelf): held on the phone so its word shows given, and not told twice.
    func hold(_ surface: String, _ thing: String, _ mark: String) {
        guard held.insert(Self.key(surface, thing, mark)).inserted else { return }
        UserDefaults.standard.set(Array(held.prefix(2000)), forKey: Self.heldKey)
    }

    func say(_ surface: String, _ thing: String, title: String, words: String) {
        let text = words.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        send(Body(surface: surface, thing: thing, mark: "say", on: true, title: title, words: text, url: ""))
    }

    private func send(_ body: Body) {
        guard !Self.quiet, let data = try? JSONEncoder().encode(body) else { return }
        waiting.append(data)
        if waiting.count > 200 { waiting.removeFirst(waiting.count - 200) }
        UserDefaults.standard.set(waiting, forKey: Self.waitingKey)
        flush()
    }

    // Everything waiting, in order; what the house did not hear stays.
    func flush() {
        guard !waiting.isEmpty, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        let batch = waiting
        Task {
            let house = HouseClient(baseAddress: address)
            var heard = 0
            for data in batch {
                if await house.mark(data) == .unheard { break }
                heard += 1
            }
            if heard > 0 {
                waiting.removeFirst(min(heard, waiting.count))
                UserDefaults.standard.set(waiting, forKey: Self.waitingKey)
            }
        }
    }
}

// The row itself: two plain words, More and Keep, each a full thumb's
// target, in ink that reads; gilt once given. Pressed and held anywhere, the
// row opens its second half: Less, and a word of his own.
struct MarkRow<Trailing: View>: View {
    let surface: String
    let thing: String
    let title: String
    var url: String = ""
    var ink: Color = Theme.ink
    var startsOpen = false
    // What stands at the row's far end (a piece's links), on the same line.
    @ViewBuilder var trailing: () -> Trailing

    @ObservedObject private var marks = Marks.shared
    // The second half, opened by a hold on this row and on no other;
    // `startsOpen` stands one row open for the house's eyes.
    @State private var open = false
    @State private var writing = false
    @State private var words = ""
    @State private var said = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
                word("More", mark: "more", says: "More of this")
                word(marks.has(surface, thing, "keep") ? "Kept" : "Keep", mark: "keep",
                     says: marks.has(surface, thing, "keep") ? "Kept" : "Keep")
                if open {
                    word("Less", mark: "less", says: "Less of this")
                        .transition(.opacity)
                    lettered(said ? "Said" : "Say", lit: writing || said)
                        .onTapGesture {
                            withAnimation(.snappy) { writing.toggle() }
                            focused = writing
                        }
                        .accessibilityLabel("Say something about this")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityIdentifier("mark say")
                        .transition(.opacity)
                }
                Spacer(minLength: 8)
                trailing()
            }
            .background {
                // The bare stretch of the row takes the hold too.
                Color.clear
                    .contentShape(Rectangle())
                    .onLongPressGesture(minimumDuration: 0.35) { unfold() }
            }
            if writing {
                HStack(alignment: .bottom, spacing: 10) {
                    TextField("A word on this", text: $words, axis: .vertical)
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(ink)
                        .lineLimit(1...5)
                        .focused($focused)
                        .accessibilityLabel("A word on this")
                    Text("SEND")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(1.4)
                        .foregroundStyle(Theme.gilt.opacity(words.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1))
                        .frame(minWidth: 44, minHeight: 30)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard !words.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                            marks.say(surface, thing, title: title, words: words)
                            words = ""
                            focused = false
                            withAnimation(.snappy) { writing = false; said = true }
                        }
                        .accessibilityLabel("Send")
                        .accessibilityAddTraits(.isButton)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Theme.gilt.opacity(0.5), lineWidth: 0.5))
                .padding(.bottom, 8)
            }
        }
        .onAppear { if startsOpen { open = true } }
        .onChange(of: marks.held.count) { _, _ in Haptic.tick() }
        .onChange(of: open) { _, _ in Haptic.soft() }
        .accessibilityAction(named: open ? "Fewer marks" : "More marks: less, and a word") { unfold() }
    }

    private func unfold() {
        withAnimation(.snappy) {
            open.toggle()
            if !open { writing = false }
        }
    }

    // One mark as a word: a tap gives or takes it, a hold opens the rest.
    private func word(_ name: String, mark: String, says: String) -> some View {
        let on = marks.has(surface, thing, mark)
        return lettered(name, lit: on)
            .onTapGesture { marks.toggle(surface, thing, mark, title: title, url: url) }
            .onLongPressGesture(minimumDuration: 0.35) { unfold() }
            .accessibilityLabel(says)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { marks.toggle(surface, thing, mark, title: title, url: url) }
            .accessibilityIdentifier("mark " + mark)
    }

    private func lettered(_ name: String, lit: Bool) -> some View {
        Text(name.uppercased())
            .font(.system(size: 11.5, weight: lit ? .bold : .medium))
            .tracking(1.6)
            // Ink a strict eye passes on bone and on lamp black; given, the
            // word turns gilt and heavier over a firm gilt rule.
            .foregroundStyle(lit ? Theme.gilt : ink.opacity(0.84))
            .padding(.bottom, 4)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Theme.gilt.opacity(lit ? 1 : 0)).frame(height: 1.25)
            }
            .padding(.trailing, 22)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
    }
}

extension MarkRow where Trailing == EmptyView {
    init(surface: String, thing: String, title: String, url: String = "", ink: Color = Theme.ink) {
        self.init(surface: surface, thing: thing, title: title, url: url, ink: ink, trailing: { EmptyView() })
    }
}

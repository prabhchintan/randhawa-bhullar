import SwiftUI
import WidgetKit

// Settings, on the letter's own paper: one calm ground, bone by day and
// lamp black by night, each room named in gilt small capitals over a
// hairline. First where the house is, typed once and kept in the Keychain,
// with a plain way to see that it answers; then what the phone tells the
// house, each his to begin and to stop; then the colophon.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var address: String = Keychain.loadHouseAddress() ?? ""
    @State private var status: String?
    @State private var checking = false
    @FocusState private var typing: Bool

    private var typed: String { address.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            head
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    SettingsRoom("The house") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("The house\u{2019}s address")
                                .font(.system(.footnote, design: .serif))
                                .foregroundStyle(Theme.ink.opacity(0.74))
                            TextField("", text: $address, prompt: Text("as the house gave it").foregroundStyle(Theme.ink.opacity(0.4)))
                                .font(.system(.body, design: .serif))
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.URL)
                                .submitLabel(.done)
                                .focused($typing)
                                .foregroundStyle(Theme.ink)
                                // The house's eyes never photograph the address.
                                .redacted(reason: Keychain.override == nil ? [] : .placeholder)
                                .frame(minHeight: 44)
                                .overlay(alignment: .bottom) {
                                    Rectangle()
                                        .fill(Theme.ink.opacity(0.3))
                                        .frame(height: 0.5)
                                        .accessibilityHidden(true)
                                }
                                .accessibilityLabel("The house\u{2019}s address")
                                .accessibilityIdentifier("address")
                        }
                        SettingsActions {
                            SettingsAction("Save") {
                                typing = false
                                Keychain.saveHouseAddress(typed)
                                // The widget asks the new house at once.
                                WidgetCenter.shared.reloadAllTimelines()
                                Task { await check(saved: true) }
                            }
                            .disabled(typed.isEmpty)
                            SettingsAction("See if it answers", quiet: true) {
                                typing = false
                                Task { await check(saved: false) }
                            }
                            .disabled(checking || typed.isEmpty)
                        }
                        if checking || status != nil {
                            Text(checking ? "Asking the house." : status ?? "")
                                .font(.system(.body, design: .serif).italic())
                                .foregroundStyle(Theme.ink.opacity(0.8))
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityIdentifier("answer")
                        }
                    }
                    #if !targetEnvironment(macCatalyst)
                    NoticesSection()
                    #endif
                    // What the phone tells the house, gathered: each sense its own
                    // room, each asked for there and each his to stop. The Mac has none.
                    #if !targetEnvironment(macCatalyst)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What the phone tells the house")
                            .font(.system(.title3, design: .serif).weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text("Each is yours to begin and to stop.")
                            .font(.system(.footnote, design: .serif).italic())
                            .foregroundStyle(Theme.ink.opacity(0.7))
                    }
                    .padding(.top, 10)
                    .padding(.bottom, -6)
                    .id("senses")
                    WhereaboutsSection()
                    PhoneWordSection()
                    HealthSection()
                    MotionSection()
                        .id("motion")
                    #endif
                    Colophon()
                        .padding(.top, 12)
                        .padding(.bottom, 36)
                        .id("colophon")
                }
                .padding(.horizontal, 28)
                .padding(.top, 8)
                .padding(.bottom, 40)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            // For the house's eyes: `--open senses` opens on the senses,
            // `--open motion` on How you move; `--open apps` on Which app you open;
            // `--open foot` on the colophon.
            .onAppear {
                let args = ProcessInfo.processInfo.arguments
                guard let i = args.firstIndex(of: "--open"), i + 1 < args.count else { return }
                switch args[i + 1] {
                case "senses": reader.scrollTo("senses", anchor: .top)
                case "motion": reader.scrollTo("motion", anchor: .bottom)
                case "apps": reader.scrollTo("apps", anchor: .top)
                case "foot": reader.scrollTo("colophon", anchor: .bottom)
                default: break
                }
            }
            }
        }
        .background(Theme.plaque.ignoresSafeArea())
    }

    // The sheet's head: the way back in gilt small capitals, the name in the serif.
    private var head: some View {
        ZStack {
            Text("Settings")
                .font(.system(.headline, design: .serif).weight(.semibold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack {
                Text("Done")
                    .font(Theme.label(.subheadline))
                    .tracking(1)
                    .foregroundStyle(Theme.gilt)
                    .frame(minWidth: 64, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { dismiss() }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("done")
                Spacer()
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 10)
        .frame(minHeight: 60)
        // Held at the system bar's largest size, so Done and the title never meet.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    // Whether the house answers at the address as typed, said in a plain sentence.
    private func check(saved: Bool) async {
        checking = true
        defer { checking = false }
        let lead = saved ? "Saved. " : ""
        do {
            let health = try await HouseClient(baseAddress: typed).health()
            status = lead + (health.ok ? "The house answers." : "The house answered, but not well.")
        } catch {
            status = lead + "The house does not answer from here."
        }
    }
}

// The foot of the page, the way a catalogue closes: which build is in his
// hand and the day it was made, so a TestFlight install can be told apart.
struct Colophon: View {
    private static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
    private static let made: Date? = Bundle.main.executableURL.flatMap {
        try? FileManager.default.attributesOfItem(atPath: $0.path)[.modificationDate] as? Date
    }

    private var day: String? {
        guard let made = Self.made else { return nil }
        let style = Calendar.current.isDate(made, equalTo: .now, toGranularity: .year)
            ? Date.FormatStyle().day().month(.wide)
            : Date.FormatStyle().day().month(.wide).year()
        return made.formatted(style)
    }

    var body: some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(Theme.gilt)
                .frame(width: 72, height: 1)
                .padding(.bottom, 8)
                .accessibilityHidden(true)
            Text("chintan, build \(Self.build)")
                .font(Theme.label())
                .tracking(1)
                .foregroundStyle(Theme.gilt)
            if let day {
                Text("made \(day)")
                    .font(Theme.label(.caption))
                    .tracking(0.8)
                    .foregroundStyle(Theme.ink.opacity(0.7))
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// A room of Settings: a hairline, its name in gilt small capitals, what it
// holds, and a note in the body's quiet ink.
struct SettingsRoom<Content: View>: View {
    let name: String
    let note: String?
    @ViewBuilder let content: Content

    init(_ name: String, note: String? = nil, @ViewBuilder content: () -> Content) {
        self.name = name
        self.note = note
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle()
                .fill(Theme.gilt.opacity(0.32))
                .frame(height: 0.5)
                .accessibilityHidden(true)
            Text(name)
                .font(Theme.label())
                .tracking(1.2)
                .foregroundStyle(Theme.gilt)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 4)
            content
            if let note {
                Text(note)
                    .font(.system(.footnote, design: .serif))
                    .foregroundStyle(Theme.ink.opacity(0.74))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// What the house last heard, in the serif, its hour in gilt beside it; at the
// accessibility sizes the hour stands under the words, so neither breaks.
struct HeardLine: View {
    let words: String
    let hour: String
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        let layout = size.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        layout {
            Text(words)
                .font(.system(.title2, design: .serif))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(hour)
                .font(Theme.label(.subheadline))
                .tracking(0.6)
                .foregroundStyle(Theme.gilt)
        }
        .accessibilityElement(children: .combine)
    }
}

// A thing to press on the wall: its name in small serif capitals inside a
// gilt hairline frame, square cornered like a wall label, or the quiet ink
// for a thing that stops. It darkens under the thumb and ticks.
struct SettingsAction: View {
    let title: String
    var quiet = false
    let run: () -> Void
    @Environment(\.isEnabled) private var enabled
    @State private var pressed = 0

    init(_ title: String, quiet: Bool = false, run: @escaping () -> Void) {
        self.title = title
        self.quiet = quiet
        self.run = run
    }

    var body: some View {
        Button {
            pressed += 1
            run()
        } label: {
            Text(title)
        }
        .buttonStyle(Framed(tone: quiet ? Theme.ink.opacity(0.72) : Theme.gilt))
        .opacity(enabled ? 1 : 0.4)
        .sensoryFeedback(.selection, trigger: pressed)
    }

    private struct Framed: ButtonStyle {
        let tone: Color

        func makeBody(configuration: Configuration) -> some View {
            let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
            configuration.label
                .font(.system(.subheadline, design: .serif).weight(.semibold).lowercaseSmallCaps())
                .tracking(0.8)
                .foregroundStyle(tone)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(shape.fill(tone.opacity(configuration.isPressed ? 0.2 : 0.07)))
                .overlay(shape.strokeBorder(tone.opacity(0.6), lineWidth: 1))
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.snappy(duration: 0.15), value: configuration.isPressed)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }
}

// A room's things to press, side by side, or one under another when the
// words are too large to share a line.
struct SettingsActions<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { content }
            VStack(alignment: .leading, spacing: 4) { content }
        }
    }
}

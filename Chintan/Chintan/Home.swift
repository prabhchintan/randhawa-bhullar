import SwiftUI
import UIKit

// The clock is the app's, not a screen's: bone over the painting (Info.plist,
// light content), put away with the wall for the painting alone, and turned
// to graphite while the letter's bone paper is under it. The app's own
// switches, old but the only ones when no screen is asked.
private protocol ClockSetting {
    static func hide(_ away: Bool)
    static func dark(_ dark: Bool)
}

enum Clock {
    static func hide(_ away: Bool) { (OldClock.self as ClockSetting.Type).hide(away) }
    static func dark(_ dark: Bool) { (OldClock.self as ClockSetting.Type).dark(dark) }
}

private enum OldClock: ClockSetting {
    @available(iOS, deprecated: 9.0)
    static func hide(_ away: Bool) {
        // The Mac's wall has no clock of the app's to hide.
        #if !targetEnvironment(macCatalyst)
        UIApplication.shared.setStatusBarHidden(away, with: .fade)
        #endif
    }

    @available(iOS, deprecated: 9.0)
    static func dark(_ dark: Bool) {
        #if !targetEnvironment(macCatalyst)
        UIApplication.shared.setStatusBarStyle(dark ? .darkContent : .lightContent, animated: true)
        #endif
    }
}

// The phone's touch, asked outright at the act (Prab, 2026-12-25 11:22:
// "Haptics don't work"): a soft bump for a thing that opens or stands
// alone, a light one for a turn of the wall, a tick for a choice, and the
// system's yes or no when the house answers.
@MainActor enum Haptic {
    private static let softly = UIImpactFeedbackGenerator(style: .soft)
    private static let lightly = UIImpactFeedbackGenerator(style: .light)
    private static let choice = UISelectionFeedbackGenerator()
    private static let answer = UINotificationFeedbackGenerator()

    static func soft() { softly.impactOccurred(); softly.prepare() }
    static func light() { lightly.impactOccurred(); lightly.prepare() }
    static func tick() { choice.selectionChanged(); choice.prepare() }
    static func said(_ yes: Bool) { answer.notificationOccurred(yes ? .success : .warning) }
    static func ready() { softly.prepare(); lightly.prepare(); choice.prepare() }
}

// For the house's eyes: `--open WORD` opens the app on one of its states
// (line, label, alone, letter and letter-..., book, person), so a plate can
// be taken of it. A phone never passes it.
enum Eyes {
    static let word: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "--open"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    // `--row LINE` opens a thing as its notice would.
    static let row: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "--row"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()
}

// How words are cut to their room on Home. A line of the day is never cut
// mid-word and never ends in three dots: it ends on a clause when one falls
// near, and what does not fit waits one tap away, in the line's own plaque.
// A row's sub is one line, ended on a whole phrase.
enum Fit {
    // Small words a cut never ends on.
    private static let loose: Set<String> = ["a", "an", "the", "of", "to", "in", "on", "at", "by", "for", "with", "from",
                                             "and", "or", "but", "than", "that", "which", "who", "what", "is", "are", "was",
                                             "their", "his", "her", "its", "they", "he", "she", "it", "as", "so", "any", "may"]

    private static func tall(_ s: NSAttributedString, _ width: CGFloat) -> CGFloat {
        s.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                       options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
    }

    private static func wide(_ s: String, _ font: UIFont) -> CGFloat {
        ceil((s as NSString).size(withAttributes: [.font: font]).width)
    }

    // The words with whatever trails loosely taken off: a comma, a small word.
    private static func tidy(_ words: ArraySlice<Substring>) -> ArraySlice<Substring> {
        var kept = words
        while kept.count > 1, let last = kept.last,
              loose.contains(last.lowercased().trimmingCharacters(in: .punctuationCharacters)) {
            kept = kept.dropLast()
        }
        return kept
    }

    private static func said(_ words: ArraySlice<Substring>) -> String {
        var cut = words.joined(separator: " ")
        while let last = cut.last, ",;:\u{00B7} ".contains(last) { cut.removeLast() }
        return cut
    }

    // The line within so many lines. Whole when it fits; else the longest
    // run of whole words that leaves room for `tail` (the small gilt word
    // that says more waits), ended on a clause or a sentence when one closes
    // within the last line and a half. The second value says it was cut.
    static func line(_ text: String, font: UIFont, width: CGFloat, lines: Int,
                     tail: String, tailFont: UIFont) -> (String, Bool) {
        let most = ceil(font.lineHeight * CGFloat(lines)) + 1
        if tall(NSAttributedString(string: text, attributes: [.font: font]), width) <= most { return (text, false) }
        let words = text.split(separator: " ")
        func fits(_ n: Int) -> Bool {
            let s = NSMutableAttributedString(string: words[..<n].joined(separator: " "), attributes: [.font: font])
            s.append(NSAttributedString(string: tail, attributes: [.font: tailFont, .kern: 1.6]))
            return tall(s, width) <= most
        }
        var low = 1
        var high = words.count
        while low < high {
            let mid = (low + high + 1) / 2
            if fits(mid) { low = mid } else { high = mid - 1 }
        }
        // A clause that closes near the end is the better place to stop.
        let whole = words[..<low].joined(separator: " ").count
        let reach = Int(Double(whole) / Double(lines) * 1.5)
        var at = low
        var gone = 0
        while at > 1, gone <= reach {
            if let last = words[at - 1].last, ".,;:!?".contains(last) {
                return (said(words[..<at]), true)
            }
            gone += words[at - 1].count + 1
            at -= 1
        }
        return (said(tidy(words[..<low])), true)
    }

    // One line of a row: whole when it fits; else whole words, ended at the
    // last comma, colon or middle dot when one falls in its second half, and
    // never on a small word.
    static func phrase(_ text: String, font: UIFont, width: CGFloat) -> String {
        if wide(text, font) <= width { return text }
        let words = text.split(separator: " ")
        var n = words.count
        while n > 1, wide(words[..<n].joined(separator: " "), font) > width { n -= 1 }
        let fit = words[..<n]
        let half = fit.joined(separator: " ").count / 2
        var at = n
        var gone = 0
        while at > 1, gone <= half {
            let word = words[at - 1]
            if word == "\u{00B7}" { return said(words[..<(at - 1)]) }
            if let last = word.last, ",;:".contains(last) { return said(words[..<at]) }
            gone += word.count + 1
            at -= 1
        }
        return said(tidy(fit))
    }

    // A museum's line set over as many lines as it needs, each a whole
    // piece of sense (Prab, 2026-12-26 08:58: "chunks of coherent info as
    // opposed to random words or two at the end"). Whole when it fits; else
    // on the fewest lines, broken where it costs least: free after a comma,
    // colon or semicolon, dearer between plain words, never after a small
    // word, and the lines kept near one length, so none is a stray word.
    static func sense(_ text: String, font: UIFont, width: CGFloat) -> [String] {
        if wide(text, font) <= width { return [text] }
        let words = text.split(separator: " ").map(String.init)
        let m = words.count
        guard m > 1, m <= 80 else { return [text] }
        // The fewest lines the width allows, filling each to the edge.
        var least = 1, cur = ""
        for word in words {
            let t = cur.isEmpty ? word : cur + " " + word
            if !cur.isEmpty, wide(t, font) > width { least += 1; cur = word } else { cur = t }
        }
        // What a break after word i costs: nothing at a joint (a comma, colon
        // or semicolon), a toll elsewhere, far more after a
        // small word (of, the, and), which never ends a line.
        func toll(_ i: Int) -> CGFloat {
            let word = words[i]
            if let last = word.last, ",;:".contains(last) { return 0 }
            if word.count <= 3, word.allSatisfy({ $0.isLetter }) { return width * width * 4 }
            return width * width * 0.15
        }
        let far = CGFloat.greatestFiniteMagnitude
        // The best setting on n lines: the least sum of squared line widths and
        // tolls. Returns the lines, their cost, and how many breaks fell off a joint.
        func set(_ n: Int) -> (lines: [String], cost: CGFloat, rough: Int)? {
            guard n >= 1, n <= m else { return nil }
            var best = [[CGFloat]](repeating: [CGFloat](repeating: far, count: m + 1), count: n + 1)
            var from = [[Int]](repeating: [Int](repeating: 0, count: m + 1), count: n + 1)
            best[0][0] = 0
            for k in 1...n {
                for i in k...m {
                    for j in (k - 1)..<i where best[k - 1][j] < far {
                        let w = wide(words[j..<i].joined(separator: " "), font)
                        if w > width, i - j > 1 { continue }
                        let cost = best[k - 1][j] + w * w + (i < m ? toll(i - 1) : 0)
                        if cost < best[k][i] { best[k][i] = cost; from[k][i] = j }
                    }
                }
            }
            guard best[n][m] < far else { return nil }
            var lines: [String] = [], rough = 0, i = m
            for k in stride(from: n, to: 0, by: -1) {
                let j = from[k][i]
                lines.insert(words[j..<i].joined(separator: " "), at: 0)
                if j > 0, toll(j - 1) > 0 { rough += 1 }
                i = j
            }
            return (lines, best[n][m], rough)
        }
        guard let tight = set(least) else { return [text] }
        // One line more is taken only when it lets every break fall at a joint.
        if tight.rough > 0, let loose = set(least + 1), loose.rough == 0 { return loose.lines }
        return tight.lines
    }

    // The visitors' places: two only when both fit on the line, else the
    // first and how many more came.
    static func places(_ sub: String, count: Int, font: UIFont, width: CGFloat) -> String {
        if wide(sub, font) <= width { return sub }
        let dot = " \u{00B7} "
        guard let first = sub.components(separatedBy: dot).first, !first.isEmpty else { return phrase(sub, font: font, width: width) }
        let others = max(count - 1, 1)
        let f = NumberFormatter()
        f.numberStyle = .spellOut
        let more = "and \(f.string(from: others as NSNumber) ?? "\(others)") more"
        for name in [first, first.components(separatedBy: ", ").first ?? first] {
            let both = name + dot + more
            if wide(both, font) <= width { return both }
        }
        return phrase(first, font: font, width: width)
    }

    // The serif at a size, upright or italic, as UIKit measures it.
    static func serif(_ size: CGFloat, italic: Bool = false) -> UIFont {
        var descriptor = UIFont.systemFont(ofSize: size).fontDescriptor
        descriptor = descriptor.withDesign(.serif) ?? descriptor
        if italic { descriptor = descriptor.withSymbolicTraits(.traitItalic) ?? descriptor }
        return UIFont(descriptor: descriptor, size: size)
    }
}

#if !targetEnvironment(macCatalyst)
// The phone's whole frame since 2026-12-25: one Home over the one painting,
// no bar and no pages. One tap on the bare picture, or a pinch, leaves the
// painting alone, as it always did (Prab, 2026-12-25 11:22; a morning of
// two taps read to him as the full screen gone). There a tap brings Home
// back and a second tap in the same moment likes the work, a hold keeps
// it, a pinch looks closer, and a swipe walks the works the phone holds,
// either way and round.
struct Shell: View {
    @StateObject private var gallery = Gallery()
    @ObservedObject private var home = HomeStore.shared
    @ObservedObject private var marks = Marks.shared
    @ObservedObject private var push = Push.shared
    @ObservedObject private var letter = LetterStore.shared
    @Environment(\.scenePhase) private var phase
    @State private var alone = Eyes.word == "alone" || Eyes.word?.hasPrefix("saved") == true
    // The clock goes with the wall and comes back only once the wall has.
    @State private var clockAway = Eyes.word == "alone" || Eyes.word?.hasPrefix("saved") == true
    // A pinch on the painting alone: how far in, and from where.
    @GestureState(resetTransaction: Transaction(animation: .smooth)) private var pinch = Pinch()
    @State private var turned = 0
    // What the last keep or like came to, said for a moment in the foot.
    @State private var foot: Foot?
    @State private var footSaid = 0
    // For a moment after a tap brought Home back: the second tap is the like.
    @State private var lingering = false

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
            // The tap ledger: each visit front to back, each painting for as
            // long as it leads the wall, the painting alone; kept on the
            // phone and handed to the house as the app leaves.
            .onChange(of: phase, initial: true) { _, now in
                if now == .active {
                    Taps.shared.begin("app")
                    if let id = gallery.painting?.id { Taps.shared.begin("painting", id: id) }
                    if Date.now.timeIntervalSince(home.readAt) > 60 { Task { await refresh() } }
                    marks.flush()
                } else if now == .background {
                    Taps.shared.leave()
                }
            }
            .onChange(of: gallery.painting?.id, initial: true) { _, now in
                Taps.shared.end("painting")
                if let now { Taps.shared.begin("painting", id: now) }
            }
            .onChange(of: alone) { _, now in
                if now { Taps.shared.begin("painting.alone", id: gallery.painting?.id) } else { Taps.shared.end("painting.alone") }
            }
            // A notice tapped while the painting stands alone brings Home back
            // first; a letter opened quiets its notice and the badge.
            .onChange(of: push.asked) { _, now in if now != nil, alone { back() } }
            .onChange(of: letter.opened) { _, now in push.opened(now) }
            // A tap on the widget (chintan://painting/ID) lands on Home, its
            // work on the wall when the phone holds it. It once opened the
            // painting alone, and he tapped straight back out.
            .onOpenURL { url in
                guard url.scheme == "chintan", url.host == "painting" else { return }
                Taps.shared.source = "widget"
                let id = url.lastPathComponent
                if alone { back() }
                Task { if !id.isEmpty, id != "/" { await gallery.choose(id: id) } }
            }
    }

    private var hung: some View {
        HomeView(alone: $alone, liked: likedNow, lessed: lessedNow, kept: keptNow, keep: { keep() }, like: { like() }, less: { like("less") }, yours: { yours() })
            // Alone, Home and its shade step away; the picture stays.
            .opacity(alone ? 0 : 1)
            .allowsHitTesting(!alone)
            .overlay { aloneLayer }
            .overlay { keptLine }
            // Alone, the home indicator steps back with the clock.
            .persistentSystemOverlays(alone ? .hidden : .automatic)
            .background { Painting(zoom: pinch.zoom, anchor: pinch.anchor) }
            .onChange(of: alone) { _, now in
                Haptic.soft()
                if now { clockAway = true }
            }
            .onAppear { Haptic.ready() }
            .onChange(of: clockAway, initial: true) { _, away in Clock.hide(away) }
            .environmentObject(gallery)
            .tint(Theme.giltOnArt)
    }

    // One read of the house: Home's words in one answer, then the shelf only
    // if the day's work is not already the phone's.
    private func refresh() async {
        await home.read()
        push.count()
        await gallery.load(lead: home.body?.painting)
    }

    // Over Home: the painting alone, or for a moment after a tap brought
    // Home back, the catch for the second tap that likes the work.
    @ViewBuilder private var aloneLayer: some View {
        if alone {
            looking
        } else if lingering {
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
                .onTapGesture { lingering = false; like() }
                .accessibilityHidden(true)
        }
    }

    // The painting alone, nothing lettered on it at all.
    private var looking: some View {
        Color.clear
            .contentShape(Rectangle())
            .ignoresSafeArea()
            // The hold saves the work to his Photos, his heaviest mark; the
            // walk holds with `--keep-staged`, so its hold never saves one.
            .onLongPressGesture(minimumDuration: 0.6, maximumDistance: 12) {
                save(staged: ProcessInfo.processInfo.arguments.contains("--keep-staged"))
            }
            .onTapGesture {
                back()
                // Home starts back at once; a second tap in the next moment,
                // the span of the system's double tap, is the like.
                lingering = true
                Task {
                    try? await Task.sleep(for: .seconds(0.35))
                    lingering = false
                }
            }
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
            .accessibilityValue(likedNow ? "Liked" : lessedNow ? "Less like this" : "")
            .accessibilityHint("Double tap to bring Home back. Swipe up or down to turn.")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { back() }
            .accessibilityAction(named: "Save to Photos") { save() }
            .accessibilityAction(named: likedNow ? "Take back the like" : "More like this, and keep") { like() }
            .accessibilityAction(named: lessedNow ? "Take back the less" : "Less like this") { like("less") }
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: walk(1)
                case .decrement: walk(-1)
                @unknown default: break
                }
            }
            .accessibilityIdentifier("alone")
    }

    // The answer to a keep or a like, in the screen's foot where the home
    // indicator stands, over a short shade: gilt for a yes, saffron for a
    // no, gone after a few seconds. Never on the painting itself.
    private var keptLine: some View {
        GeometryReader { g in
            let room = max(g.safeAreaInsets.bottom, 20)
            if let line = foot {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Text(line.words)
                        .font(Theme.label(.caption))
                        .tracking(1)
                        .foregroundStyle(line.gilt ? Theme.giltOnArt : Theme.saffron)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(.top, 2)
                        .frame(maxWidth: .infinity)
                        .frame(height: room, alignment: .top)
                        .background(alignment: .bottom) {
                            LinearGradient(colors: [Theme.lampBlack.opacity(0.78), Theme.lampBlack.opacity(0)],
                                           startPoint: .bottom, endPoint: .top)
                                .frame(height: room * 2.4)
                        }
                        .offset(y: g.safeAreaInsets.bottom)
                }
                .transition(.opacity)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
            }
        }
    }

    private func keep(staged: Bool = false) {
        Task {
            let id = gallery.painting?.id
            let answer = await gallery.keep(staged: staged)
            if case .kept = answer { Taps.shared.note("painting.keep", id: id) }
            // Kept, now or before: the card's own word says so from here on.
            switch answer {
            case .kept, .already: if let id, !staged { marks.hold("painting", id, "keep") }
            default: break
            }
            let (words, gilt): (String, Bool) = switch answer {
            case .kept: ("Kept, in the baithak", true)
            case .already: ("Already in the baithak", true)
            case .noDoor: ("Not kept yet; it will not hold", false)
            case .unheard: ("Not kept; out of reach just now", false)
            }
            await say(Foot(words: words, gilt: gilt), aloud: words)
        }
    }

    // The card's Yours: his own wall and back. The swipes walk whichever is up.
    private func yours(staged: Bool = false) {
        Task {
            if gallery.walkingOwn {
                await gallery.walkShelf()
                Taps.shared.note("painting.own", id: "back")
                await say(Foot(words: "Back to today's wall", gilt: true), aloud: "Back to today's wall")
                return
            }
            let answer = await gallery.walkOwn(staged: staged)
            let (words, gilt): (String, Bool) = switch answer {
            case .opened(let n): ("Your wall: \(n) work\(n == 1 ? "" : "s"), the newest first", true)
            case .empty: ("Nothing on your wall yet; keep or like a work", false)
            case .unheard: ("Your wall is out of reach just now", false)
            }
            if gallery.walkingOwn { Taps.shared.note("painting.own", id: "open") }
            await say(Foot(words: words, gilt: gilt), aloud: words)
        }
    }

    // Whether the work on the wall is one he has liked, by the shelf's own id.
    private var likedNow: Bool {
        guard let id = gallery.painting?.id else { return false }
        return marks.has("painting", id, "more")
    }

    private var lessedNow: Bool {
        guard let id = gallery.painting?.id else { return false }
        return marks.has("painting", id, "less")
    }

    private var keptNow: Bool {
        guard let id = gallery.painting?.id else { return false }
        return marks.has("painting", id, "keep")
    }

    // His like on the work, or his less: "more" or "less" told to the house
    // under the work's own id, so the house leans the days toward its hand
    // and school or away; given already, the same act takes it back. One
    // dial, so the one given takes the other off. Held on the phone only
    // once heard.
    // The second tap: more like this, and the work kept in the baithak, as
    // one (Prab, 2026-12-26 02:57). Held on the phone at once and told to the
    // house when it is in reach, so the gesture answers with no house at all.
    // A like taken back leaves the work kept.
    private func like(_ mark: String = "more") {
        guard let p = gallery.painting, let id = p.id else { return }
        let on = !marks.has("painting", id, mark)
        let title = p.title ?? ""
        marks.toggle("painting", id, mark, title: title)
        var kept = false
        if on, mark == "more", !marks.has("painting", id, "keep") {
            marks.toggle("painting", id, "keep", title: title)
            kept = true
        }
        Taps.shared.note(mark == "more" ? (on ? "painting.like" : "painting.unlike") : (on ? "painting.less" : "painting.unless"), id: id)
        let words = !on ? "Taken back" : mark == "less" ? "Less like this" : kept ? "More like this, and kept" : "More like this"
        Task { await say(Foot(words: words, gilt: true), aloud: words) }
    }

    // The hold on the painting alone: the work into his Photos, and the
    // heaviest of his marks with it. A save is a like and a keep as well.
    private func save(staged: Bool = false) {
        guard let p = gallery.painting, let id = p.id else { return }
        Task {
            let answer = await gallery.saveToPhotos(staged: staged)
            if answer == .saved, !staged {
                let title = p.title ?? ""
                for mark in ["save", "more", "keep"] where !marks.has("painting", id, mark) {
                    marks.toggle("painting", id, mark, title: title)
                }
                Taps.shared.note("painting.save", id: id)
            }
            let (words, gilt): (String, Bool) = switch answer {
            case .saved: ("Saved to your Photos", true)
            case .refused: ("Not saved; Photos is closed to chintan in Settings", false)
            case .failed: ("Not saved; the picture is not on the phone yet", false)
            }
            await say(Foot(words: words, gilt: gilt), aloud: words)
        }
    }

    // A line risen in the foot, said aloud, and let go after a few seconds.
    private func say(_ line: Foot, aloud: String) async {
        withAnimation(.smooth) { foot = line }
        Haptic.said(line.gilt)
        footSaid += 1
        UIAccessibility.post(notification: .announcement, argument: aloud)
        let shown = footSaid
        try? await Task.sleep(for: .seconds(3.5))
        if footSaid == shown { withAnimation(.smooth) { foot = nil } }
    }

    private func walk(_ by: Int) {
        // Round at either end, so a swipe always turns, left or right.
        Task {
            if await gallery.turn(by, wrap: true) {
                turned += 1
                Haptic.light()
                Taps.shared.note("painting.walk")
            }
        }
    }

    private func back() {
        withAnimation(.smooth) {
            alone = false
        // Put away again before this ends, the clock stays away.
        } completion: { if !alone { clockAway = false } }
    }
}

// Home: the day's painting, full bleed and untouched, and at its foot one
// legend over a shade, the way a plate carries its caption. A small gilt
// kicker (the date, whose line it is); the line whole, in the italic; a gilt
// hairline; then up to three rows of words, each the full width and a
// thumb tall: the letter, the visitors, one named thing for today, absent
// when there is nothing true to say; and the painting's label in one quiet
// line at the very foot, its museum card and Settings on a hold, with the
// house's week as two small rings at its far end (his ask, 2026-12-30).
// Nothing else: no bar, no chips. The words are the house's (HomeStore);
// the first frame sets the copy the phone kept.
struct HomeView: View {
    @Binding var alone: Bool
    let liked: Bool
    let lessed: Bool
    let kept: Bool
    let keep: () -> Void
    let like: () -> Void
    let less: () -> Void
    let yours: () -> Void

    @EnvironmentObject private var gallery: Gallery
    @ObservedObject private var home = HomeStore.shared
    // The rings touched: for a few seconds the foot says them in words.
    @State private var meterSaid = 0
    @State private var meterOpen = false
    @ObservedObject private var letter = LetterStore.shared
    @ObservedObject private var push = Push.shared
    @Environment(\.openURL) private var openURL
    @State private var lineOpen = Eyes.word == "line"
    @State private var labelOpen = Eyes.word == "label"
    @State private var showLetter = Eyes.word?.hasPrefix("letter") ?? false
    @State private var showVisitors = Eyes.word == "book" || Eyes.word == "person"
    @State private var showSettings = ProcessInfo.processInfo.arguments.contains("--settings")
    // The thing a notice named, on its own small sheet.
    @State private var thing: ThingView.Thing? = Eyes.row.map { .init(row: $0) }
    // How tall the legend stands, so the shade begins a little above it.
    @State private var legendHeight: CGFloat = 320
    @Environment(\.dynamicTypeSize) private var textSize
    // Sizes that grow with his text size as far as Home does (the largest
    // standard size) and no further, like the lettering they sit beside.
    // Set small and fine (Prab, 2026-12-25 11:22: the line smaller, the
    // whole "smaller much more elegant sizing").
    private var lineSize: CGFloat { scaled(16.5, .callout) }
    private var subSize: CGFloat { scaled(12, .caption1) }
    private var titleSize: CGFloat { scaled(15, .subheadline) }
    private var capSize: CGFloat { scaled(9.5, .caption2) }
    private var labelColumn: CGFloat { scaled(72, .caption2) }
    private var caps: Font { .system(size: capSize, design: .serif).weight(.semibold) }

    private func scaled(_ base: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        let held = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(min(textSize, .xxxLarge)))
        return UIFontMetrics(forTextStyle: style).scaledValue(for: base, compatibleWith: held)
    }

    private static let margin: CGFloat = 22
    private var measure: CGFloat { UIScreen.main.bounds.width - Self.margin * 2 }

    var body: some View {
        VStack(spacing: 0) {
            bare
            legend
                // The legend stands at its own height at any text size; the
                // painting above takes what is left.
                .fixedSize(horizontal: false, vertical: true)
                // Under the label's card the legend steps back, so the card
                // is read alone on the painting.
                .opacity(labelOpen ? 0 : 1)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { legendHeight = $0 }
        }
        .background(alignment: .bottom) { shade }
        .overlay(alignment: .bottom) {
            if labelOpen, let painting = gallery.painting, painting.title != nil {
                // The card stays up while he marks it, so each word is seen
                // to turn (Prab, 2026-12-30: the card folded under his thumb
                // and the words never changed colour). A tap on the picture
                // folds it, as before.
                LabelPlaque(painting: painting, liked: liked, lessed: lessed, kept: kept, own: gallery.walkingOwn,
                            keep: keep, like: like, less: less, yours: yours,
                            settings: { fold(); showSettings = true })
                    .padding(.horizontal, Self.margin - 6)
                    .padding(.bottom, 10)
                    .transition(.scale(scale: 0.6, anchor: .bottomLeading).combined(with: .opacity))
            }
        }
        // Home is lettered on the painting, so it is night here in either mode.
        .environment(\.colorScheme, .dark)
        // Home grows to the largest standard text and holds there, so the
        // legend never takes the painting.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onChange(of: labelOpen) { _, now in
            if now { Haptic.soft(); Taps.shared.begin("label", id: gallery.painting?.id) } else { Taps.shared.end("label") }
        }
        .onChange(of: thing) { _, now in if now != nil { Taps.shared.note("thing") } }
        .onChange(of: lineOpen) { _, _ in Haptic.tick() }
        .onChange(of: showVisitors) { _, now in if now { Taps.shared.begin("book") } else { Taps.shared.end("book") } }
        // Home from a letter is where the phone asks, once, whether the
        // house may say when the next one is in.
        .fullScreenCover(isPresented: $showLetter, onDismiss: {
            Task {
                try? await Task.sleep(for: .seconds(0.6))
                if !showLetter { await push.ask() }
            }
        }) {
            LetterView(eyes: Eyes.word)
        }
        .sheet(item: $thing) { ThingView(thing: $0) }
        .onChange(of: push.asked, initial: true) { _, now in if let now { follow(now) } }
        .sheet(isPresented: $showVisitors) {
            VisitorsView(since: Eyes.word == nil ? GuestBook.looked : GuestBook.monthAgo, openBusiest: Eyes.word == "person")
                .presentationBackground(.ultraThinMaterial)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSettings) {
            // Settings stands on the letter's paper, in the phone's own light or dark.
            SettingsView()
                .presentationBackground(Theme.plaque)
        }
    }

    // Where a tapped notice leads. Whatever else stands open is put away
    // first, since one sheet will not rise while another is leaving.
    private func follow(_ asked: Push.Asked) {
        push.asked = nil
        Taps.shared.source = "push"
        if labelOpen { fold() }
        if lineOpen { foldLine() }
        Task { await home.read(); push.count() }
        if case .letter(let no) = asked {
            letter.wanted = no
            if showLetter { return }
        }
        let busy = showLetter || showVisitors || showSettings || thing != nil
        (showLetter, showVisitors, showSettings, thing) = (false, false, false, nil)
        Task {
            if busy { try? await Task.sleep(for: .seconds(0.8)) }
            switch asked {
            case .letter: showLetter = true
            case .board(let row): thing = .init(row: row)
            }
        }
    }

    private func fold() { withAnimation(.snappy) { labelOpen = false } }

    // The bare picture above the legend. A tap, or a pinch, leaves the
    // painting alone (with something standing open, the tap folds it
    // first); a hold raises the museum's card, with keep, more and less.
    private var bare: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.45, maximumDistance: 16) {
                guard gallery.painting?.title != nil else { return }
                if lineOpen { foldLine() }
                withAnimation(.snappy) { labelOpen = true }
            }
            .onTapGesture {
                if labelOpen || lineOpen {
                    if labelOpen { fold() }
                    if lineOpen { foldLine() }
                } else {
                    withAnimation(.smooth) { alone = true }
                }
            }
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { pinch in
                        if pinch.magnification > 1.12, !alone { withAnimation(.smooth) { alone = true } }
                    }
            )
            .accessibilityElement()
            .accessibilityLabel(gallery.painting?.title ?? "The painting")
            .accessibilityAddTraits(.isImage)
            .accessibilityHint("Double tap to see the painting alone")
            .accessibilityAction(named: "The painting alone") { alone = true }
            .accessibilityIdentifier("painting")
    }

    // The shade is the tool that lets bone and gilt read on any picture: it
    // rises from nothing a little above the legend to a held dark under its
    // first line, pale work or dark.
    private var shade: some View {
        let rise: CGFloat = 96
        let whole = legendHeight + rise
        let top = rise / max(whole, 1)
        return LinearGradient(stops: [.init(color: .black.opacity(0), location: 0),
                                      .init(color: .black.opacity(0.46), location: top * 0.6),
                                      .init(color: .black.opacity(0.76), location: top),
                                      .init(color: .black.opacity(0.86), location: min(top + 0.22, 0.96)),
                                      .init(color: .black.opacity(0.92), location: 1)],
                              startPoint: .top, endPoint: .bottom)
            .frame(height: whole)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let line = home.body?.line {
                theLine(line)
            } else {
                kicker(nil)
            }
            let rows = shownRows
            if !rows.isEmpty {
                Rectangle()
                    .fill(Theme.giltOnArt.opacity(0.5))
                    .frame(height: 0.5)
                    .padding(.top, 12)
                    .accessibilityHidden(true)
                ForEach(Array(rows.enumerated()), id: \.element.id) { n, row in
                    if n > 0 {
                        Rectangle()
                            .fill(Theme.bone.opacity(0.14))
                            .frame(height: 0.5)
                            .accessibilityHidden(true)
                    }
                    wordRow(row)
                }
            }
            label
        }
        .padding(.horizontal, Self.margin)
        .padding(.bottom, 2)
    }

    // The rows as the house orders them, a row it gave no words left out;
    // and, on a phone that has never been told where the house is, the one
    // row that opens Settings.
    private var shownRows: [HomeBody.Row] {
        if let rows = home.body?.rows { return rows.filter { !$0.title.isEmpty } }
        if (Keychain.loadHouseAddress() ?? "").isEmpty {
            return [.init(key: "settings", label: "SETTINGS", title: "Where the house is", sub: "not yet told")]
        }
        return []
    }

    // The date, a middle dot, whose line it is: one row of small gilt
    // capitals, always one line. A long name gives way by rule: the house's
    // own short form when it sends one, then the name's first clause ("PAUL
    // BARAN" of "PAUL BARAN, 1926 TO 2011"), then the date in short. Words
    // kept from a day gone by, with the house out of reach, say so here and
    // nowhere else: "from" and their own day, a shade quieter.
    private func kicker(_ line: HomeBody.Line?) -> some View {
        let day = home.body?.dateWords ?? Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day())
        let from = home.stale ? "from " : ""
        let whose = (line?.kicker.plainDashes ?? "").uppercased()
        let clause = whose.components(separatedBy: ", ").first ?? whose
        let short = (line?.kickerShort?.plainDashes ?? "").uppercased()
        var names: [String] = [whose]
        for name in [short, clause] where !name.isEmpty && !names.contains(name) { names.append(name) }
        let brief = Self.brief(day)
        // Each way of saying it, longest first; the first that fits one line stands.
        var tries = names.map { (day, $0) } + names.dropFirst().map { (brief, $0) }
        tries.append((brief, Fit.phrase(clause, font: Fit.serif(capSize), width: measure * 0.5)))
        let last = tries.count - 1
        func one(_ n: Int) -> some View { kickerText(from + tries[min(n, last)].0, tries[min(n, last)].1) }
        return ViewThatFits(in: .horizontal) {
            one(0)
            one(1)
            one(2)
            one(3)
            one(4)
            one(5)
            kickerText(from + brief, "")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(whose.isEmpty ? from + day : from + day + ", " + whose.capitalized)
        .accessibilityIdentifier("date")
    }

    private func kickerText(_ date: String, _ whose: String) -> some View {
        (Text(date.uppercased()).foregroundStyle(home.stale ? Theme.bone.opacity(0.78) : Theme.giltOnArt)
         + Text(whose.isEmpty ? "" : "  \u{00B7}  " + whose).foregroundStyle(Theme.giltOnArt))
            .font(caps)
            .tracking(1.4)
            .lineLimit(1)
            .fixedSize()
            .shadow(color: .black.opacity(0.75), radius: 2.5)
    }

    // "Friday, December 25" in short: "Fri, Dec 25".
    static func brief(_ day: String) -> String {
        day.split(separator: " ").map { word -> String in
            let bare = word.trimmingCharacters(in: .punctuationCharacters)
            guard bare.count > 3, bare.allSatisfy(\.isLetter) else { return String(word) }
            return word.replacingOccurrences(of: bare, with: String(bare.prefix(3)))
        }.joined(separator: " ")
    }

    // Home's one line, whole: up to four lines of the italic; a longer one
    // ends on a clause and the small gilt word MORE. Tapped, it stands on its plaque with the longer telling
    // and his marks; again, it folds.
    private func theLine(_ line: HomeBody.Line) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if lineOpen {
                Text(line.kicker.plainDashes.uppercased())
                    .font(.system(.caption2, design: .serif).weight(.medium))
                    .tracking(1.2)
                    .foregroundStyle(Theme.gilt)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                kicker(line)
            }
            if lineOpen {
                Text(line.more.plainDashes)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                MarkRow(surface: "line", thing: line.thing, title: line.text)
            } else {
                // Cut, it closes on a small gilt word, set like the other
                // small capitals: the rest is one tap away. Never dots.
                lineText(line.text.plainDashes)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: .black.opacity(0.55), radius: 4)
                    .accessibilityLabel(line.text.plainDashes)
            }
        }
        .padding(.horizontal, lineOpen ? 16 : 0)
        .padding(.top, lineOpen ? 13 : 0)
        .padding(.bottom, lineOpen ? 4 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if lineOpen {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.plaque.opacity(0.97))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.gilt.opacity(0.55), lineWidth: 0.5))
            }
        }
        .padding(.horizontal, lineOpen ? -6 : 0)
        .contentShape(Rectangle())
        .onTapGesture {
            if lineOpen {
                foldLine()
            } else {
                withAnimation(.snappy) { lineOpen = true }
                Taps.shared.begin("line", id: line.kind)
            }
        }
        .accessibilityElement(children: lineOpen ? .contain : .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(lineOpen ? "Folds it" : "Opens the whole of it, with your marks")
        .accessibilityIdentifier("line")
    }

    private func lineText(_ whole: String) -> Text {
        let (cut, more) = Fit.line(whole, font: Fit.serif(lineSize, italic: true), width: measure, lines: textSize >= .xxLarge ? 3 : 4,
                                   tail: "   MORE", tailFont: Fit.serif(capSize))
        let said = Text(cut).font(.system(size: lineSize, design: .serif).italic()).foregroundStyle(Theme.bone.opacity(0.96))
        guard more else { return said }
        return said + Text("\u{2002}\u{2009}MORE")
            .font(caps)
            .tracking(1.6)
            .foregroundStyle(Theme.giltOnArt)
    }

    private func foldLine() {
        withAnimation(.snappy) { lineOpen = false }
        Taps.shared.end("line")
    }

    // One row of words: the gilt label, the title, the italic under it, and
    // a small gilt mark at the far end when the row opens something. Label,
    // title and mark sit on one baseline, the labels in one column; at the
    // largest text the label stands over its title, so neither is clipped.
    private func wordRow(_ row: HomeBody.Row) -> some View {
        let due = row.key == "today" ? row.row : nil
        let opens = row.key == "letter" || row.key == "visitors" || row.key == "settings" || row.url != nil || due != nil
        let unread = row.key == "letter" && (row.issue ?? 0) > letter.opened
        let stacked = textSize >= .xxLarge
        let width = measure - (stacked ? 0 : labelColumn) - (opens ? 20 : 0)
        let title = Fit.phrase((row.title + (unread ? ", unread" : "")).plainDashes, font: Fit.serif(titleSize), width: width)
        let name = Text(row.label.uppercased())
            .font(caps)
            .tracking(1.6)
            .foregroundStyle(Theme.giltOnArt)
            .lineLimit(1)
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            if !stacked { name.frame(width: labelColumn, alignment: .leading) }
            VStack(alignment: .leading, spacing: 2) {
                if stacked { name.padding(.bottom, 2) }
                Text(title)
                    .font(.system(size: titleSize, design: .serif))
                    .foregroundStyle(Theme.bone)
                    .lineLimit(1)
                if let sub = row.sub, !sub.isEmpty {
                    // One line, ended on a whole phrase; the visitors' two
                    // places only when both fit.
                    let face = Fit.serif(subSize, italic: true)
                    Text(row.key == "visitors"
                         ? Fit.places(sub.plainDashes, count: row.count ?? 2, font: face, width: width - 2)
                         : Fit.phrase(sub.plainDashes, font: face, width: width - 2))
                        .font(.system(size: subSize, design: .serif).italic())
                        .foregroundStyle(Theme.bone.opacity(0.8))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            if opens {
                Text("\u{203A}")
                    .font(.system(size: 16, design: .serif))
                    .foregroundStyle(Theme.giltOnArt.opacity(0.9))
                    .frame(width: 16, alignment: .trailing)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, stacked ? 11 : 7)
        .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture { open(row) }
        // A hold opens what a tap does: he reached for a thing's details
        // that way first (2026-12-30).
        .onLongPressGesture(minimumDuration: 0.35, maximumDistance: 16) { open(row) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([row.label.capitalized, row.title + (unread ? ", unread" : ""), row.sub ?? ""]
            .filter { !$0.isEmpty }.joined(separator: ". ").plainDashes)
        .accessibilityAddTraits(opens ? .isButton : [])
        .accessibilityAction { open(row) }
        .accessibilityIdentifier(row.key)
    }

    // What a row opens: the letter, the book, Settings, a thing due on its
    // own sheet, or the page the house named.
    private func open(_ row: HomeBody.Row) {
        Haptic.tick()
        switch row.key {
        case "letter": showLetter = true
        case "visitors": showVisitors = true
        case "settings": showSettings = true
        default:
            // A thing due stands whole on its own sheet: when it falls, its
            // reasons, and Done.
            if row.key == "today", let line = row.row, !line.isEmpty {
                thing = .init(row: line)
                return
            }
            guard let url = row.url.flatMap(URL.init(string:)), url.scheme == "https" || url.scheme == "http" else { return }
            openURL(url)
        }
    }

    // The painting's label, one quiet line: its title in short, where and
    // when. Held, the museum's whole card rises, with keep, more like this,
    // and Settings.
    @ViewBuilder private var label: some View {
        if let painting = gallery.painting, let title = painting.title {
            let short = Self.short(title.plainDashes)
            let maker = Self.maker(painting)
            let year = (painting.year ?? "").plainDashes
            let tail = [maker, year].filter { !$0.isEmpty }.joined(separator: ", ")
            let room = measure - (home.body?.meters == nil ? 0 : Self.ringsWide)
            HStack(spacing: 0) {
                Group {
                    if meterOpen, let words = meterWords {
                        labelText(words)
                    } else {
                        ViewThatFits(in: .horizontal) {
                            if !tail.isEmpty { labelText(short + "  \u{00B7}  " + tail) }
                            if !year.isEmpty { labelText(short + "  \u{00B7}  " + year) }
                            labelText(short)
                            labelText(Fit.phrase(short, font: Fit.serif(11, italic: true), width: room))
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.35, maximumDistance: 24) {
                    withAnimation(.snappy) { labelOpen.toggle() }
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint("Opens the museum's card, with keep and Settings")
                .accessibilityAction { withAnimation(.snappy) { labelOpen.toggle() } }
                .accessibilityAction(named: "Keep this painting") { keep() }
                .accessibilityAction(named: "Settings") { showSettings = true }
                .accessibilityIdentifier("label")
                rings
            }
            .opacity(labelOpen ? 0.3 : 1)
        } else {
            // No work on the wall yet: the hold still reaches Settings.
            Color.clear
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.35) { showSettings = true }
                .accessibilityElement()
                .accessibilityLabel("Settings")
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { showSettings = true }
                .accessibilityIdentifier("label")
        }
    }

    // The house's week as two small rings at the foot's far end, the whole
    // and the top model: gilt on a faint track, saffron once nine tenths
    // are spent. An eye on it and nothing more; touched, the foot says the
    // two in words for a few seconds. Absent when the house sent none.
    private static let ringsWide: CGFloat = 52

    @ViewBuilder private var rings: some View {
        if let m = home.body?.meters, m.week != nil || m.top != nil {
            HStack(spacing: 7) {
                if let week = m.week { ring(week) }
                if let top = m.top { ring(top) }
            }
            .frame(width: Self.ringsWide, height: 40, alignment: .trailing)
            .contentShape(Rectangle())
            .onTapGesture {
                Haptic.tick()
                Taps.shared.note("meter")
                meterSaid += 1
                let shown = meterSaid
                withAnimation(.smooth) { meterOpen = true }
                Task {
                    try? await Task.sleep(for: .seconds(4))
                    if meterSaid == shown { withAnimation(.smooth) { meterOpen = false } }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(meterWords ?? "The week")
            .accessibilityIdentifier("meters")
        }
    }

    private func ring(_ fraction: Double) -> some View {
        let spent = min(max(fraction, 0), 1)
        return ZStack {
            Circle().stroke(Theme.bone.opacity(0.22), lineWidth: 1.5)
            Circle().trim(from: 0, to: max(spent, 0.02))
                .stroke(spent >= 0.9 ? Theme.saffron : Theme.giltOnArt, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 13, height: 13)
    }

    // "Week 38%  ·  top model 66%  ·  resets Wed 9 PM"
    private var meterWords: String? {
        guard let m = home.body?.meters else { return nil }
        var parts: [String] = []
        if let week = m.week { parts.append("Week \(Int((week * 100).rounded()))%") }
        if let top = m.top { parts.append("top model \(Int((top * 100).rounded()))%") }
        if let resets = m.resets, !resets.isEmpty { parts.append("resets " + resets) }
        return parts.isEmpty ? nil : parts.joined(separator: "  \u{00B7}  ")
    }

    private func labelText(_ words: String) -> some View {
        Text(words)
            .font(.system(size: 11, design: .serif).italic())
            .foregroundStyle(Theme.bone.opacity(0.72))
            .lineLimit(1)
            .fixedSize()
    }

    // A long museum title in its first clause: "Habbaza meets Bashir under
    // a tree" of "..., from a Tuti-nama (Tales of a Parrot): Twenty-fourth Night".
    static func short(_ title: String) -> String {
        guard title.count > 34 else { return title }
        var cut = title
        for mark in [", from ", ": ", " (", ", "] {
            if let r = cut.range(of: mark), cut.distance(from: cut.startIndex, to: r.lowerBound) >= 12 {
                cut = String(cut[..<r.lowerBound])
            }
        }
        return cut
    }

    // Who or where, in its fewest words: "Mughal India" of "Mughal India,
    // court of Akbar (reigned 1556-1605)".
    static func maker(_ painting: HouseClient.Painting) -> String {
        var name = (painting.artist ?? "").plainDashes
        if let open = name.range(of: " (") { name = String(name[..<open.lowerBound]) }
        if let comma = name.range(of: ", ") { name = String(name[..<comma.lowerBound]) }
        return name
    }
}

// One line of the museum's card on the plaque, measured in the room it is
// given and broken by sense (Fit.sense), never on a stray word.
private struct SenseLine: View {
    let words: String
    let style: UIFont.TextStyle
    let ink: Color
    var italic = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var room: CGFloat = 0

    var body: some View {
        let size = UIFont.preferredFont(forTextStyle: style).pointSize
        let lines = room > 0 ? Fit.sense(words, font: Fit.serif(size, italic: italic), width: room - 1) : [words]
        Text(lines.joined(separator: "\n"))
            .font(italic ? .system(size: size, design: .serif).italic() : .system(size: size, design: .serif))
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GeometryReader { g in
                Color.clear
                    .onAppear { room = g.size.width }
                    .onChange(of: g.size.width) { _, w in room = w }
            })
            .accessibilityLabel(words)
    }
}

// The label held: the wall card read close up, the year in gilt, the title
// in the serif, the artist and who they were, and under a hairline the
// credit; then, as plain words to press, keep, more like this, and Settings.
private struct LabelPlaque: View {
    let painting: HouseClient.Painting
    let liked: Bool
    let lessed: Bool
    let kept: Bool
    let own: Bool
    let keep: () -> Void
    let like: () -> Void
    let less: () -> Void
    let yours: () -> Void
    let settings: () -> Void

    var body: some View {
        let (name, about) = Self.split((painting.artist ?? "").plainDashes)
        VStack(alignment: .leading, spacing: 8) {
            if let year = painting.year, !year.isEmpty {
                Text(year.plainDashes)
                    .font(Theme.label(.caption))
                    .tracking(0.8)
                    .foregroundStyle(Theme.gilt)
            }
            SenseLine(words: (painting.title ?? "").plainDashes, style: .headline, ink: Theme.ink, italic: true)
            if !name.isEmpty || about != nil {
                VStack(alignment: .leading, spacing: 2) {
                    if !name.isEmpty {
                        Text(name)
                            .font(.system(.subheadline, design: .serif))
                            .foregroundStyle(Theme.ink)
                    }
                    if let about {
                        SenseLine(words: about, style: .footnote, ink: Theme.ink.opacity(0.75))
                    }
                }
            }
            if let medium = painting.medium, !medium.isEmpty {
                SenseLine(words: medium.plainDashes, style: .footnote, ink: Theme.ink.opacity(0.75))
            }
            if let credit = painting.credit, !credit.isEmpty {
                Rectangle()
                    .fill(Theme.gilt.opacity(0.5))
                    .frame(width: 36, height: 0.5)
                    .padding(.top, 2)
                SenseLine(words: credit.plainDashes, style: .caption1, ink: Theme.ink.opacity(0.7))
            }
            Rectangle()
                .fill(Theme.gilt.opacity(0.35))
                .frame(height: 0.5)
                .padding(.top, 4)
            HStack(spacing: 0) {
                word(kept ? "Kept" : "Keep", lit: kept, run: keep)
                    .accessibilityLabel(kept ? "Kept in the baithak" : "Keep this painting")
                    .accessibilityIdentifier("label keep")
                word("More", lit: liked, run: like)
                    .accessibilityLabel(liked ? "Liked. Take it back" : "More like this")
                    .accessibilityIdentifier("label like")
                word("Less", lit: lessed, run: less)
                    .accessibilityLabel(lessed ? "Less like this, given. Take it back" : "Less like this")
                    .accessibilityIdentifier("label less")
                // His own wall, and lit while the swipes walk it.
                word("Yours", lit: own, run: yours)
                    .accessibilityLabel(own ? "Your wall. Back to today's" : "Your wall, everything kept, liked and saved")
                    .accessibilityIdentifier("label yours")
                Spacer(minLength: 4)
                word("Settings", run: settings)
                    .accessibilityIdentifier("settings")
            }
            .padding(.top, -6)
            .padding(.bottom, -8)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(Theme.plaque, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .plaque(radius: 14)
    }

    private func word(_ name: String, lit: Bool = false, run: @escaping () -> Void) -> some View {
        Text(name)
            .font(Theme.label(.footnote))
            .tracking(1)
            .fontWeight(lit ? .bold : .regular)
            .foregroundStyle(lit ? Theme.saffron : Theme.gilt)
            .lineLimit(1)
            // Given, the word stands over a firm rule, as a mark does in the letter.
            .padding(.bottom, 3)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Theme.saffron.opacity(lit ? 1 : 0)).frame(height: 1.25)
            }
            .animation(.snappy, value: lit)
            .padding(.trailing, 16)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .onTapGesture { Haptic.tick(); run() }
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, run)
    }

    // "Edgar Degas (French, 1834-1917)" is the name on the card and the
    // rest under it.
    private static func split(_ artist: String) -> (String, String?) {
        guard let open = artist.range(of: " ("), artist.hasSuffix(")") else { return (artist, nil) }
        let about = artist[open.upperBound...].dropLast()
        return (String(artist[..<open.lowerBound]), about.isEmpty ? nil : String(about))
    }
}
#endif

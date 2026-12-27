import SwiftUI
import UIKit

extension Work {
    // "Edgar Degas (French, 1834-1917)" is the name on the card and the
    // rest under it.
    var maker: (name: String, about: String?) {
        let whole = (artist ?? "").plainDashes
        guard let open = whole.range(of: " ("), whole.hasSuffix(")") else { return (whole, nil) }
        let about = String(whole[open.upperBound...].dropLast())
        return (String(whole[..<open.lowerBound]), about.isEmpty ? nil : about)
    }

    // A long museum title in its first clause, for one quiet line.
    var shortTitle: String {
        let whole = (title ?? "Untitled").plainDashes
        guard whole.count > 34 else { return whole }
        var cut = whole
        for mark in [", from ", ": ", " (", ", "] {
            if let found = cut.range(of: mark),
               cut.distance(from: cut.startIndex, to: found.lowerBound) >= 12 {
                cut = String(cut[..<found.lowerBound])
            }
        }
        return cut
    }

    // The label in one line: the short title, who or where, and when.
    var brief: String {
        var who = maker.name
        if let comma = who.range(of: ", ") { who = String(who[..<comma.lowerBound]) }
        if who.lowercased() == "unknown" { who = "" }
        let tail = [who, (year ?? "").plainDashes].filter { !$0.isEmpty }.joined(separator: ", ")
        return tail.isEmpty ? shortTitle : shortTitle + "  \u{00B7}  " + tail
    }

    // The museum's own page for the work, when the feed names a web address.
    var page: URL? {
        guard let url, let link = URL(string: url), link.scheme == "https" else { return nil }
        return link
    }

    // The museum, when the credit line has not already named it.
    var museumIfUnsaid: String? {
        guard let museum, !museum.isEmpty,
              !(credit ?? "").localizedCaseInsensitiveContains(museum) else { return nil }
        return museum
    }
}

// One line of the museum's card, measured in the room it is given and
// broken by sense, never on a stray word. It grows with the reader's text.
struct SenseLine: View {
    let words: String
    var style: UIFont.TextStyle = .footnote
    var ink: Color = Theme.ink
    var italic = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var room: CGFloat = 0

    var body: some View {
        // Read again whenever the text size changes.
        let size = UIFont.preferredFont(forTextStyle: style,
                                        compatibleWith: UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))).pointSize
        let lines = room > 0 ? Fit.sense(words, font: Fit.serif(size, italic: italic), width: room - 1) : [words]
        Text(lines.joined(separator: "\n"))
            .font(italic ? .system(size: size, design: .serif).italic() : .system(size: size, design: .serif))
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .background {
                GeometryReader { frame in
                    Color.clear
                        .onAppear { room = frame.size.width }
                        .onChange(of: frame.size.width) { _, wide in room = wide }
                }
            }
            .accessibilityLabel(words)
    }
}

// The museum's card, read close up: the year in gilt, the title in the
// italic, who made it and who they were, of what, and under a hairline by
// whose gift and in which museum. The lines only; what a screen lets the
// reader do with the work goes under them (LabelPlaque).
struct LabelLines: View {
    let work: Work

    var body: some View {
        let maker = work.maker
        VStack(alignment: .leading, spacing: 8) {
            if let year = work.year, !year.isEmpty {
                Text(year.plainDashes)
                    .font(Theme.label(.caption))
                    .tracking(0.8)
                    .foregroundStyle(Theme.gilt)
            }
            SenseLine(words: (work.title ?? "Untitled").plainDashes, style: .headline, italic: true)
                .accessibilityAddTraits(.isHeader)
            if !maker.name.isEmpty || maker.about != nil {
                VStack(alignment: .leading, spacing: 2) {
                    if !maker.name.isEmpty {
                        SenseLine(words: maker.name, style: .subheadline)
                    }
                    if let about = maker.about {
                        SenseLine(words: about, style: .footnote, ink: Theme.ink.opacity(0.75))
                    }
                }
            }
            if let medium = work.medium, !medium.isEmpty {
                SenseLine(words: medium.plainDashes, style: .footnote, ink: Theme.ink.opacity(0.75))
            }
            let credit = (work.credit ?? "").plainDashes
            let museum = work.museumIfUnsaid
            if !credit.isEmpty || museum != nil {
                Hairline()
                    .frame(width: 36)
                    .padding(.top, 2)
                if !credit.isEmpty {
                    SenseLine(words: credit, style: .caption1, ink: Theme.ink.opacity(0.72))
                }
                if let museum {
                    SenseLine(words: museum, style: .caption1, ink: Theme.ink.opacity(0.72))
                }
            }
        }
        .multilineTextAlignment(.leading)
    }
}

// The label held: the card on its plaque, and under a hairline plain words
// to press. More likes the work (a note on the phone, lit in saffron once
// given), Save puts it in Photos with its card, Museum opens the museum's
// own page, Close folds the card.
struct LabelPlaque: View {
    let work: Work
    let liked: Bool
    let like: () -> Void
    let save: () -> Void
    let close: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        // Whole when it fits the room; at the largest text it scrolls
        // inside its own plaque, never off the screen.
        ViewThatFits(in: .vertical) {
            card
            ScrollView { card }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .plaque()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("label plaque")
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 8) {
            LabelLines(work: work)
            Hairline(strength: 0.35)
                .padding(.top, 4)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    words
                    Spacer(minLength: 8)
                    closing
                }
                VStack(alignment: .leading, spacing: 0) {
                    words
                    closing
                }
            }
            .padding(.top, -6)
            .padding(.bottom, -8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var words: some View {
        word("More", lit: liked, run: like)
            .accessibilityLabel(liked ? "Liked. Take it back" : "More like this")
            .accessibilityIdentifier("label like")
        word("Save", run: save)
            .accessibilityLabel("Save to Photos")
            .accessibilityIdentifier("label save")
        if let page = work.page {
            word("Museum") { openURL(page) }
                .accessibilityLabel("The museum's page")
                .accessibilityIdentifier("label museum")
        }
    }

    private var closing: some View {
        word("Close", run: close)
            .padding(.trailing, -22)
            .accessibilityLabel("Close the label")
            .accessibilityIdentifier("label close")
    }

    private func word(_ name: String, lit: Bool = false, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            Text(name)
                .font(Theme.label(.footnote))
                .tracking(1)
                .foregroundStyle(lit ? Theme.saffron : Theme.gilt)
                .lineLimit(1)
                .padding(.trailing, 22)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

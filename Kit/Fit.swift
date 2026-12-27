import UIKit

// How words are cut to their room. Nothing ends mid-word and nothing ends
// in three dots: one line stops on a whole phrase, and a longer text is set
// over as many lines as it needs, each a whole piece of sense.
enum Fit {
    // Words a line never ends on.
    private static let small: Set<String> = [
        "a", "an", "the", "of", "to", "in", "on", "at", "by", "for", "with",
        "from", "and", "or", "but", "as", "its", "his", "her", "their",
    ]
    private static let joints: Set<Character> = [",", ";", ":"]

    // The serif at a size, upright or italic, as UIKit measures it.
    static func serif(_ size: CGFloat, italic: Bool = false) -> UIFont {
        var face = UIFont.systemFont(ofSize: size).fontDescriptor
        face = face.withDesign(.serif) ?? face
        if italic { face = face.withSymbolicTraits(.traitItalic) ?? face }
        return UIFont(descriptor: face, size: size)
    }

    static func width(_ words: String, _ font: UIFont) -> CGFloat {
        ceil((words as NSString).size(withAttributes: [.font: font]).width)
    }

    private static func isSmall(_ word: String) -> Bool {
        small.contains(word.lowercased().trimmingCharacters(in: .punctuationCharacters))
    }

    private static func closed(_ words: [String]) -> String {
        var line = words.joined(separator: " ")
        while let last = line.last, joints.contains(last) || last == " " || last == "\u{00B7}" {
            line.removeLast()
        }
        return line
    }

    // One line. Whole when it fits; else the most whole words that do,
    // ended at a comma, colon or semicolon when one falls in the line's
    // second half, and never on a small word.
    static func phrase(_ text: String, font: UIFont, width room: CGFloat) -> String {
        if width(text, font) <= room { return text }
        let words = text.split(separator: " ").map(String.init)
        var count = words.count
        while count > 1, width(words[..<count].joined(separator: " "), font) > room { count -= 1 }
        // A joint in the second half is the better place to stop.
        for end in stride(from: count, to: Swift.max(count / 2, 1), by: -1) {
            if let last = words[end - 1].last, joints.contains(last) {
                return closed(Array(words[..<end]))
            }
        }
        var kept = Array(words[..<count])
        while kept.count > 1, let last = kept.last, isSmall(last) { kept.removeLast() }
        return closed(kept)
    }

    // A text over as many lines as it needs. Whole when it fits one; else
    // on the fewest lines the width allows, broken where it costs least:
    // free after a comma, colon or semicolon, dearer between plain words,
    // dearest after a small word, and the lines kept near one length so
    // none is a stray word. One line more is taken only when it lets every
    // break fall at a joint.
    static func sense(_ text: String, font: UIFont, width room: CGFloat) -> [String] {
        guard room > 0, width(text, font) > room else { return [text] }
        let words = text.split(separator: " ").map(String.init)
        let total = words.count
        guard total > 1, total <= 80 else { return [text] }
        let gap = width(" ", font)
        let spans = words.map { width($0, font) }
        // Running sums, so a line's width is one subtraction.
        var sums: [CGFloat] = [0]
        for span in spans { sums.append(sums[sums.count - 1] + span) }
        func span(_ from: Int, _ to: Int) -> CGFloat {
            sums[to] - sums[from] + gap * CGFloat(to - from - 1)
        }
        // What a break after word i costs.
        func toll(_ i: Int) -> CGFloat {
            if let last = words[i].last, joints.contains(last) { return 0 }
            if isSmall(words[i]) { return room * room * 4 }
            return room * room * 0.15
        }
        // The fewest lines, filling each to the edge.
        var fewest = 1
        var start = 0
        for end in 1...total where span(start, end) > room && end - start > 1 {
            fewest += 1
            start = end - 1
        }

        let never = CGFloat.greatestFiniteMagnitude
        // The cheapest setting on exactly `lines` lines, and how many of
        // its breaks fell off a joint.
        func set(_ lines: Int) -> (lines: [String], rough: Int)? {
            guard lines >= 1, lines <= total else { return nil }
            var cost = [[CGFloat]](repeating: [CGFloat](repeating: never, count: total + 1), count: lines + 1)
            var back = [[Int]](repeating: [Int](repeating: 0, count: total + 1), count: lines + 1)
            cost[0][0] = 0
            for line in 1...lines {
                for end in line...total {
                    for from in (line - 1)..<end where cost[line - 1][from] < never {
                        let wide = span(from, end)
                        if wide > room, end - from > 1 { continue }
                        let slack = room - wide
                        let sum = cost[line - 1][from] + slack * slack + (end < total ? toll(end - 1) : 0)
                        if sum < cost[line][end] {
                            cost[line][end] = sum
                            back[line][end] = from
                        }
                    }
                }
            }
            guard cost[lines][total] < never else { return nil }
            var out: [String] = []
            var rough = 0
            var end = total
            for line in stride(from: lines, to: 0, by: -1) {
                let from = back[line][end]
                out.insert(words[from..<end].joined(separator: " "), at: 0)
                if from > 0, toll(from - 1) > 0 { rough += 1 }
                end = from
            }
            return (out, rough)
        }

        guard let tight = set(fewest) else { return [text] }
        if tight.rough > 0, let loose = set(fewest + 1), loose.rough == 0 { return loose.lines }
        return tight.lines
    }
}

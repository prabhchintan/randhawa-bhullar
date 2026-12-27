import UIKit

// The phone's touch, asked at the act: a soft bump for a thing that opens
// or stands alone, a light one for a turn, a tick for a choice, and the
// system's yes or no for an answer.
@MainActor
enum Haptic {
    private static let softly = UIImpactFeedbackGenerator(style: .soft)
    private static let lightly = UIImpactFeedbackGenerator(style: .light)
    private static let choice = UISelectionFeedbackGenerator()
    private static let answer = UINotificationFeedbackGenerator()

    static func ready() {
        softly.prepare()
        lightly.prepare()
        choice.prepare()
    }

    static func soft() {
        softly.impactOccurred()
        softly.prepare()
    }

    static func light() {
        lightly.impactOccurred()
        lightly.prepare()
    }

    static func tick() {
        choice.selectionChanged()
        choice.prepare()
    }

    static func said(_ yes: Bool) {
        answer.notificationOccurred(yes ? .success : .warning)
    }
}

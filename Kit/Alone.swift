import Photos
import SwiftUI
import UIKit

// The wall: the painted ground under a screen, and the painting alone. One
// tap (the screen asks, through `alone`) and every control leaves; a tap
// brings them back. Alone, a pinch looks closer, up to four times; a swipe
// turns the day's works, round at either end; a hold saves the work to
// Photos with the museum's card lettered into its corner.
struct Wall<Content: View>: View {
    @ObservedObject var feed: Feed
    @Binding var alone: Bool
    // The veil over the picture while the screen's own things stand on it.
    var veil: Double = 0
    var foot: Double = 0
    // The screen's own things. They are handed the wall's save, so a label
    // can ask for it and the answer is said in the one place.
    @ViewBuilder var content: (_ save: @escaping () -> Void) -> Content

    @GestureState(resetTransaction: Transaction(animation: .smooth)) private var pinch = Pinch()
    @State private var said: Said?
    @State private var saidCount = 0

    private struct Pinch: Equatable {
        var zoom: CGFloat = 1
        var anchor: UnitPoint = .center
    }

    private struct Said: Equatable {
        let words: String
        let good: Bool
    }

    private var standsAlone: Bool { alone && feed.image != nil }

    var body: some View {
        content({ save() })
            .opacity(standsAlone ? 0 : 1)
            .allowsHitTesting(!standsAlone)
            .accessibilityHidden(standsAlone)
            // The catch for alone's touches stays in place and is only
            // switched on and off, so nothing fades out over the controls.
            .overlay {
                looking
                    .allowsHitTesting(standsAlone)
                    .accessibilityHidden(!standsAlone)
            }
            .overlay { footLine }
            .background {
                PaintedGround(image: feed.image, veil: standsAlone ? 0 : veil, foot: standsAlone ? 0 : foot,
                              zoom: standsAlone ? pinch.zoom : 1, anchor: pinch.anchor)
            }
            .persistentSystemOverlays(standsAlone ? .hidden : .automatic)
            .statusBarHidden(standsAlone)
            .onChange(of: alone) { _, _ in Haptic.soft() }
            // With no picture there is nothing to be alone with.
            .onChange(of: feed.image == nil) { _, bare in if bare { alone = false } }
            .onAppear { Haptic.ready() }
    }

    // The painting alone, nothing lettered on it at all.
    private var looking: some View {
        Color.clear
            .contentShape(Rectangle())
            .ignoresSafeArea()
            .onLongPressGesture(minimumDuration: 0.6, maximumDistance: 12) { save() }
            .onTapGesture { back() }
            .gesture(
                MagnifyGesture()
                    .updating($pinch) { value, state, _ in
                        if state.zoom == 1 { state.anchor = value.startAnchor }
                        state.zoom = Swift.min(Swift.max(value.magnification, 1), 4)
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        let across = value.translation.width
                        guard pinch.zoom == 1, abs(across) > 60,
                              abs(across) > abs(value.translation.height) * 1.5 else { return }
                        turn(across > 0 ? -1 : 1)
                    }
            )
            .accessibilityElement()
            .accessibilityLabel(feed.work.map { ($0.title ?? "Untitled").plainDashes } ?? "The painting")
            .accessibilityValue(feed.work.map { feed.liked($0) ? "Liked" : "" } ?? "")
            .accessibilityHint("Double tap to bring everything back. Swipe up or down to turn to another work.")
            .accessibilityAddTraits([.isButton, .isImage])
            .accessibilityAction { back() }
            .accessibilityAction(named: "Save to Photos") { save() }
            .accessibilityAction(named: "More like this") { if let work = feed.work { feed.like(work) } }
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: turn(1)
                case .decrement: turn(-1)
                @unknown default: break
                }
            }
            .accessibilityIdentifier("alone")
    }

    // What a save came to, in the screen's foot over a short shade, gilt
    // for a yes and saffron for a no, gone after a few seconds. Never on
    // the painting's middle.
    private var footLine: some View {
        GeometryReader { frame in
            let room = Swift.max(frame.safeAreaInsets.bottom, 24)
            if let said {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Text(said.words)
                        .font(Theme.label(.caption))
                        .tracking(1)
                        .foregroundStyle(said.good ? Theme.giltOnArt : Theme.saffron)
                        .environment(\.colorScheme, .dark)
                        .multilineTextAlignment(.center)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        .frame(maxWidth: .infinity, minHeight: room, alignment: .top)
                        .background(alignment: .bottom) {
                            LinearGradient(colors: [Theme.lampBlack.opacity(0.82), Theme.lampBlack.opacity(0)],
                                           startPoint: .bottom, endPoint: .top)
                                .padding(.top, -room * 1.4)
                        }
                        .offset(y: frame.safeAreaInsets.bottom)
                }
                .transition(.opacity)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
            }
        }
    }

    private func back() {
        withAnimation(.smooth) { alone = false }
    }

    private func turn(_ by: Int) {
        Task {
            if await feed.turn(by) { Haptic.light() }
        }
    }

    private func save() {
        guard let work = feed.work else { return }
        Task {
            let answer = await Keepsake.save(work, file: feed.fileURL(of: work))
            let words: String
            switch answer {
            case .saved: words = "Saved to your Photos"
            case .refused: words = "Not saved. Photos is closed to this app in Settings"
            case .failed: words = "Not saved"
            }
            await say(Said(words: words, good: answer == .saved))
        }
    }

    private func say(_ line: Said) async {
        withAnimation(.smooth) { said = line }
        Haptic.said(line.good)
        saidCount += 1
        UIAccessibility.post(notification: .announcement, argument: line.words)
        let mine = saidCount
        try? await Task.sleep(for: .seconds(3.5))
        if saidCount == mine { withAnimation(.smooth) { said = nil } }
    }
}

// A work saved to Photos as a keepsake: the picture as the phone holds it,
// with the museum's whole card lettered into its bottom right corner. The
// app asks only to add, never to read the library.
enum Keepsake {
    enum Answer { case saved, refused, failed }

    static func save(_ work: Work, file: URL?) async -> Answer {
        guard let file, FileManager.default.fileExists(atPath: file.path) else { return .failed }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return .refused }
        // The lettered picture is written to a temporary file and let go
        // once Photos has it. A picture that will not letter goes bare.
        var lettered: URL?
        if let raw = UIImage(contentsOfFile: file.path), let data = card(on: raw, for: work) {
            let out = FileManager.default.temporaryDirectory.appendingPathComponent("keepsake-" + work.id + ".jpg")
            if (try? data.write(to: out, options: .atomic)) != nil { lettered = out }
        }
        defer { if let lettered { try? FileManager.default.removeItem(at: lettered) } }
        let source = lettered ?? file
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, fileURL: source, options: nil)
            }
            return .saved
        } catch {
            return .failed
        }
    }

    private struct Line {
        let words: String
        let size: CGFloat
        var italic = false
        var gilt = false
        var soft = false
    }

    // The card's lines, in the order a museum sets them.
    private static func lines(for work: Work) -> [Line] {
        var out: [Line] = []
        func add(_ words: String?, _ size: CGFloat, italic: Bool = false, gilt: Bool = false, soft: Bool = false) {
            let clean = (words ?? "").plainDashes.trimmingCharacters(in: .whitespacesAndNewlines)
            if !clean.isEmpty { out.append(Line(words: clean, size: size, italic: italic, gilt: gilt, soft: soft)) }
        }
        let maker = work.maker
        add(work.title ?? "Untitled", 40, italic: true)
        add(maker.name, 30)
        add(maker.about, 25, soft: true)
        // A year the maker's line has already said is not said twice.
        if (work.year ?? "").plainDashes != (maker.about ?? "") { add(work.year, 27, gilt: true) }
        add(work.medium, 25, soft: true)
        add(work.credit, 25, soft: true)
        add(work.museumIfUnsaid, 25, soft: true)
        return out
    }

    // The picture with its card, as JPEG bytes. The words must read on any
    // paint, so three things hold them: a soft dark shade spread from the
    // corner, deeper the paler the paint under it; a dark edge round every
    // letter; and bone ink. Sizes are in the feed's own pixels (1179 wide)
    // and follow the picture's width.
    static func card(on raw: UIImage, for work: Work) -> Data? {
        guard let pixels = raw.cgImage else { return nil }
        let size = CGSize(width: pixels.width, height: pixels.height)
        let set = lines(for: work)
        guard size.width > 200, size.height > 200, !set.isEmpty else { return nil }
        let unit = size.width / 1179
        let measure = size.width * (size.width > size.height ? 0.36 : 0.60)
        let margin = CGSize(width: 58 * unit, height: 96 * unit)
        let gap = 9 * unit

        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .right
        paragraph.lineSpacing = 3 * unit
        let edge = NSShadow()
        edge.shadowColor = UIColor.black.withAlphaComponent(0.85)
        edge.shadowBlurRadius = 7 * unit
        edge.shadowOffset = CGSize(width: 0, height: 1.5 * unit)
        let bone = Theme.flat(0xECE8DF)
        let gilt = Theme.flat(0xD1B06B)

        let blocks: [(NSAttributedString, CGFloat)] = set.map { line in
            let face = Fit.serif(line.size * unit, italic: line.italic)
            let broken = Fit.sense(line.words, font: face, width: measure - 2).joined(separator: "\n")
            let ink = line.gilt ? gilt : bone.withAlphaComponent(line.soft ? 0.88 : 1)
            let text = NSAttributedString(string: broken, attributes: [
                .font: face, .foregroundColor: ink, .paragraphStyle: paragraph, .shadow: edge,
            ])
            let box = text.boundingRect(with: CGSize(width: measure, height: .greatestFiniteMagnitude),
                                        options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            return (text, ceil(box.height))
        }
        let tall = blocks.reduce(0) { $0 + $1.1 } + gap * CGFloat(blocks.count - 1)
        let block = CGRect(x: size.width - margin.width - measure, y: size.height - margin.height - tall,
                           width: measure, height: tall)

        // How pale the paint under the card is, 0 to 1: that corner drawn
        // down to a single pixel.
        var pale: CGFloat = 0.5
        var pixel = [UInt8](repeating: 0, count: 4)
        if let corner = pixels.cropping(to: block.intersection(CGRect(origin: .zero, size: size))),
           let one = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                               space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) {
            one.interpolationQuality = .medium
            one.draw(corner, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            pale = (0.2126 * CGFloat(pixel[0]) + 0.7152 * CGFloat(pixel[1]) + 0.0722 * CGFloat(pixel[2])) / 255
        }
        let depth = 0.38 + 0.44 * pale

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let drawn = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIImage(cgImage: pixels).draw(in: CGRect(origin: .zero, size: size))
            // The shade: dark centred on the corner itself, whole under the
            // words and gone well before the picture's middle.
            let canvas = context.cgContext
            let colours = [UIColor.black.withAlphaComponent(depth).cgColor,
                           UIColor.black.withAlphaComponent(depth * 0.86).cgColor,
                           UIColor.black.withAlphaComponent(0).cgColor] as CFArray
            if let fade = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colours, locations: [0, 0.58, 1]) {
                canvas.saveGState()
                canvas.translateBy(x: size.width, y: size.height)
                canvas.scaleBy(x: (measure + margin.width) * 1.9, y: (tall + margin.height) * 1.9)
                canvas.drawRadialGradient(fade, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: [])
                canvas.restoreGState()
            }
            var y = block.minY
            for (text, height) in blocks {
                text.draw(with: CGRect(x: block.minX, y: y, width: measure, height: height),
                          options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                y += height + gap
            }
        }
        return drawn.jpegData(compressionQuality: 0.94)
    }
}

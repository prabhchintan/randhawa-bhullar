import ImageIO
import Photos
import SwiftUI
import UIKit

// The house's look, in one place: a museum at night. Bone and lamp black
// for the grounds, graphite and bone for the ink, old gold for hairlines
// and the active tab, saffron only as a single mark. Each colour has its
// own light and dark in the asset catalog. The painting is the real ground
// of every screen; the colours are for what sits on it.
enum Theme {
    static let ground: Color = Color("Ground")
    static let plaque: Color = Color("Plaque")
    static let ink: Color = Color("Ink")
    static let gilt: Color = Color("AccentColor")
    static let saffron: Color = Color("Saffron")
    static let spacing: CGFloat = 16
    static let foot: CGFloat = 96

    // What is lettered straight onto the art, in either mode.
    static let bone: Color = Color(red: 0.925, green: 0.910, blue: 0.875)
    static let lampBlack: Color = Color(red: 0.071, green: 0.067, blue: 0.063)
    static let giltOnArt: Color = Color(red: 0.788, green: 0.647, blue: 0.373)

    // A wall label: small serif capitals, tracked.
    static func label(_ style: Font.TextStyle = .footnote) -> Font {
        .system(style, design: .serif).smallCaps()
    }

    // The navigation bar is drawn by UIKit, so it is set there once,
    // transparent, so the painting runs under it. The tab bar is our own.
    @MainActor static func apply() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.largeTitleTextAttributes = [.font: serif(.largeTitle, weight: .bold)]
        appearance.titleTextAttributes = [.font: serif(.headline, weight: .semibold)]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    private static func serif(_ style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.preferredFont(forTextStyle: style)
        let weighted = base.fontDescriptor.addingAttributes([.traits: [UIFontDescriptor.TraitKey.weight: weight.rawValue]])
        let descriptor = weighted.withDesign(.serif) ?? weighted
        return UIFont(descriptor: descriptor, size: base.pointSize)
    }
}

// The gallery: the one painting under the app, and the shelf behind it. The
// shelf (today's and the days ahead) is kept on the phone, pictures and all,
// so the app opens on a painting with no house in reach and "next" is a tap
// (Prab, 2026-09-23 07:15: "a dozen or so artworks that remain downloaded for
// offline use, easily probably one of my favorite features"). His choice
// holds for the day; a new day opens on its own painting.
@MainActor
final class Gallery: ObservableObject {
    @Published var image: UIImage?
    @Published var painting: HouseClient.Painting?
    @Published var shelf: [HouseClient.Painting] = []
    // On the Mac, the picture a turn is fading from, kept under the new one.
    @Published private(set) var under: UIImage?
    // The painting that stood the day before today's, kept on the phone.
    @Published private(set) var yesterday: HouseClient.Painting?
    // His own wall (Prab, 2026-12-30 16:42, his yes): every work he kept,
    // liked or saved, the newest first, and whether the swipes walk it now.
    // The walk is the app's while it is open; a fresh launch is the day's shelf.
    @Published private(set) var own: [HouseClient.Painting] = []
    @Published private(set) var walkingOwn = false

    // Drawn pictures, the last three shown at most: each is thirteen
    // megabytes drawn at the phone's size, and the whole shelf once stayed
    // drawn. The rest wait on disk; while the app is away only the work on
    // the wall stays drawn.
    private var pictures: [String: UIImage] = [:]
    private var drawn: [String] = []
    private static let drawnKept = 3
    private var fetching = false

    init() {
        NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.away() }
        }
        #if !targetEnvironment(macCatalyst)
        // The first frame is the painting: the kept shelf and the day's work
        // are read here, before any view is drawn, the picture decoded at the
        // screen's size straight from its file. No blank wall, no house asked.
        if let data = try? Data(contentsOf: Self.shelfFile),
           let saved = try? JSONDecoder().decode([HouseClient.Painting].self, from: data), !saved.isEmpty {
            if let kept = try? Data(contentsOf: Self.yesterdayFile) {
                yesterday = try? JSONDecoder().decode(HouseClient.Painting.self, from: kept)
            }
            shelf = saved
            let first = chosen(in: saved)
            if var ui = Self.quick(Self.file(first)) {
                // For the house's eyes (`--open saved`), as in show().
                if Eyes.word?.hasPrefix("saved") == true, let raw = UIImage(contentsOfFile: Self.file(first).path),
                   let data = Self.lettered(raw, first), let seen = UIImage(data: data) {
                    ui = seen
                }
                painting = first
                image = ui
                hold(ui, for: first.key)
            }
        }
        #endif
    }

    // A kept picture decoded at once, no larger than the screen needs.
    private static func quick(_ url: URL) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let screen = UIScreen.main
        let side = max(screen.bounds.width, screen.bounds.height) * screen.scale * 1.04
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: side,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: cg)
    }

    private func hold(_ ui: UIImage, for key: String) {
        pictures[key] = ui
        drawn.removeAll { $0 == key }
        drawn.append(key)
        while drawn.count > Self.drawnKept { pictures[drawn.removeFirst()] = nil }
    }

    private func away() {
        let wall = painting?.key
        pictures = pictures.filter { $0.key == wall }
        drawn = drawn.filter { $0 == wall }
    }

    // Kept where the system never empties it on its own (Application
    // Support, since 2026-12-25); the shelf that lived in Caches moves once.
    private static let folder = Kept.folder("paintings")
    private static let shelfFile = folder.appendingPathComponent("shelf.json")
    private static let yesterdayFile = folder.appendingPathComponent("yesterday.json")
    private static let ownFile = folder.appendingPathComponent("own.json")
    private static let chosenKey = "gallery.chosen"
    private static let dayFormat: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
    private static var today: String { dayFormat.string(from: .now) }

    private static func file(_ p: HouseClient.Painting) -> URL {
        folder.appendingPathComponent(p.key + ".jpg")
    }

    // `lead` is the day's work as Home's one answer names it: a shelf that
    // already opens on it, every picture down, asks the house nothing more.
    func load(lead: HouseClient.Painting? = nil) async {
        #if targetEnvironment(macCatalyst)
        // The wall opens on the last work it hung, house or no house, and
        // then turns by asking; the shelf waits as the fallback.
        if hung.isEmpty, let data = try? Data(contentsOf: Self.hungFile),
           let saved = try? JSONDecoder().decode([HouseClient.Painting].self, from: data),
           let last = saved.last(where: { FileManager.default.fileExists(atPath: Self.file($0).path) }) {
            hung = saved.filter { FileManager.default.fileExists(atPath: Self.file($0).path) }
            await show(last, animated: image == nil)
        }
        if !hung.isEmpty || asking { return }
        if await hang() { return }
        #endif
        await stock(lead: lead)
    }

    // Whether the kept shelf is the day's, whole: it opens on the lead work
    // and every picture is on the phone.
    private func stocked(for lead: HouseClient.Painting?) -> Bool {
        guard let lead, let first = shelf.first, first.key == lead.key else { return false }
        return shelf.allSatisfy { FileManager.default.fileExists(atPath: Self.file($0).path) }
    }

    private var stockedAt = Date.distantPast

    // The shelf: what the phone already holds, then the house's, every
    // picture brought down. `show` false on the Mac's fallback, which turns
    // to the shelf itself.
    private func stock(show showing: Bool = true, lead: HouseClient.Painting? = nil) async {
        // What the phone already holds is shown at once, house or no house.
        if shelf.isEmpty, let data = try? Data(contentsOf: Self.shelfFile),
           let saved = try? JSONDecoder().decode([HouseClient.Painting].self, from: data), !saved.isEmpty {
            if let kept = try? Data(contentsOf: Self.yesterdayFile) {
                yesterday = try? JSONDecoder().decode(HouseClient.Painting.self, from: kept)
            }
            shelf = saved
            if showing { await show(chosen(in: saved), animated: image == nil) }
        } else if showing, image == nil, !shelf.isEmpty {
            await show(chosen(in: shelf), animated: true)
        }
        // The shelf is asked for when the day's work is not its first, and
        // otherwise no more than once in ten minutes.
        if stocked(for: lead) || (lead == nil && !shelf.isEmpty && Date.now.timeIntervalSince(stockedAt) < 600) { return }
        guard !fetching, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return }
        fetching = true
        defer { fetching = false }
        let house = HouseClient(baseAddress: address)
        var fresh: [HouseClient.Painting] = []
        #if targetEnvironment(macCatalyst)
        // The Mac hangs the wide shelf, landscape works chosen for its frame;
        // a house with none yet answers empty or 404, and the phone's shelf
        // is hung instead, each in its landscape cut.
        fresh = (try? await house.paintings(frame: "wall")) ?? []
        #endif
        if fresh.isEmpty { fresh = (try? await house.paintings()) ?? [] }
        if fresh.isEmpty, let one = try? await house.painting() { fresh = [one] }   // an older house
        guard !fresh.isEmpty else { return }
        stockedAt = .now
        keepYesterday(before: fresh)
        shelf = fresh
        try? JSONEncoder().encode(fresh).write(to: Self.shelfFile, options: .atomic)
        // A picture kept from before the house framed them for the phone
        // comes down again, refitted.
        for p in fresh where FileManager.default.fileExists(atPath: Self.file(p).path) && !Self.framed(Self.file(p)) {
            try? FileManager.default.removeItem(at: Self.file(p))
            pictures[p.key] = nil
        }
        // While he walks his own wall the shelf is stocked behind it, unshown.
        if showing, !walkingOwn, chosen(in: fresh).key != painting?.key || image == nil { await show(chosen(in: fresh), animated: true) }
        // The rest of the shelf comes down quietly, so next and an evening
        // without the house both have pictures; what left the shelf leaves the phone.
        for p in fresh where !FileManager.default.fileExists(atPath: Self.file(p).path) {
            _ = await fetch(p, from: house)
        }
        if own.isEmpty, let data = try? Data(contentsOf: Self.ownFile) {
            own = (try? JSONDecoder().decode([HouseClient.Painting].self, from: data)) ?? []
        }
        let keep = Set((fresh + hung + own + [yesterday].compactMap { $0 }).map { $0.key + ".jpg" } + ["shelf.json", "yesterday.json", "hung.json", "own.json"])
        for name in (try? FileManager.default.contentsOfDirectory(atPath: Self.folder.path)) ?? [] where !keep.contains(name) {
            try? FileManager.default.removeItem(at: Self.folder.appendingPathComponent(name))
        }
    }

    // The next painting on the shelf that the phone holds; his choice is
    // remembered for the day. False when there is nothing to turn to yet.
    @discardableResult
    func next() async -> Bool {
        await turn(1, wrap: true)
    }

    // One step along the paintings the phone holds, yesterday's first, then
    // today's and the days ahead. A swipe stops at either end; the label's
    // next goes round. False when there is nowhere to turn.
    @discardableResult
    func turn(_ by: Int, wrap: Bool = false) async -> Bool {
        await step(walk, by, wrap: wrap)
    }

    private func step(_ list: [HouseClient.Painting], _ by: Int, wrap: Bool) async -> Bool {
        let ready = list.filter { pictures[$0.key] != nil || FileManager.default.fileExists(atPath: Self.file($0).path) }
        guard ready.count > 1 else { return false }
        let at = ready.firstIndex { $0.key == painting?.key } ?? (by > 0 ? -1 : ready.count)
        var to = at + by
        if wrap { to = (to + ready.count) % ready.count }
        guard ready.indices.contains(to) else { return false }
        let p = ready[to]
        // The day's choice is the shelf's; a step along his own wall leaves it.
        if !walkingOwn { UserDefaults.standard.set(p.key + "|" + Self.today, forKey: Self.chosenKey) }
        await show(p, animated: true)
        return true
    }

    // What a turn to his own wall came to.
    enum Owning { case opened(Int), empty, unheard }

    // His own wall: the list the phone holds, then the house's, the newest
    // work shown and the swipes walking the rest. Every picture comes down
    // once and stays, so the wall walks with no house in reach. `staged`
    // walks the shelf as his own, for the house's eyes.
    func walkOwn(staged: Bool = false) async -> Owning {
        if own.isEmpty, let data = try? Data(contentsOf: Self.ownFile) {
            own = (try? JSONDecoder().decode([HouseClient.Painting].self, from: data)) ?? []
        }
        if staged { own = shelf }
        var house: HouseClient?
        if !staged, let address = Keychain.loadHouseAddress(), !address.isEmpty {
            let asked = HouseClient(baseAddress: address)
            house = asked
            if let fresh = try? await asked.kept(), !fresh.isEmpty {
                own = fresh
                try? JSONEncoder().encode(fresh).write(to: Self.ownFile, options: .atomic)
            }
        }
        guard !own.isEmpty else { return house == nil ? .unheard : .empty }
        // Open on the newest whose picture is here, or with none here, the
        // newest, brought down by show itself.
        let first = own.first { FileManager.default.fileExists(atPath: Self.file($0).path) } ?? own[0]
        walkingOwn = true
        await show(first, animated: true)
        guard image != nil, painting?.key == first.key else {
            walkingOwn = false
            return .unheard
        }
        if let house {
            let list = own
            Task { [weak self] in
                for p in list where !FileManager.default.fileExists(atPath: Gallery.file(p).path) {
                    guard let self, self.walkingOwn else { return }
                    _ = await self.fetch(p, from: house)
                }
            }
        }
        return .opened(own.count)
    }

    // Back to the day's shelf, on the work he chose today.
    func walkShelf() async {
        walkingOwn = false
        guard !shelf.isEmpty else { return }
        await show(chosen(in: shelf), animated: true)
    }

    // A tap on the widget: the work it hung, when the phone holds it too,
    // chosen for the day; otherwise the painting on the wall stays.
    func choose(id: String) async {
        walkingOwn = false
        guard let p = walk.first(where: { $0.id == id }), p.key != painting?.key else { return }
        UserDefaults.standard.set(p.key + "|" + Self.today, forKey: Self.chosenKey)
        await show(p, animated: true)
    }

    // What a hold on the painting alone came to, said at its foot.
    enum Keeping { case kept, already, noDoor, unheard }

    // The painting on the wall filed in the vault's baithak by the house.
    // The phone remembers only the ids the house took, so a second hold
    // says so and asks nothing. `staged` answers as the house would, unasked,
    // for the house's own eyes.
    func keep(staged: Bool = false) async -> Keeping {
        guard let p = painting, let id = p.id else { return .unheard }
        var kept = Set(UserDefaults.standard.stringArray(forKey: Self.keptKey) ?? [])
        if kept.contains(id) { return .already }
        if !staged {
            guard let address = Keychain.loadHouseAddress(), !address.isEmpty else { return .unheard }
            do {
                try await HouseClient(baseAddress: address).keep(p)
            } catch HouseError.noDoor {
                return .noDoor
            } catch {
                return .unheard
            }
            kept.insert(id)
            UserDefaults.standard.set(Array(kept), forKey: Self.keptKey)
        }
        return .kept
    }

    private static let keptKey = "gallery.kept"

    // What a hold on the painting alone came to (Prab, 2026-12-26 02:57: the
    // hold "saves the thing as a picture on my phone", and the ones he saves
    // there "have a lot of weight").
    enum Saving { case saved, refused, failed }

    // The work on the wall, as the phone holds it, added to his Photos with
    // the museum's card lettered into its bottom right corner (Prab,
    // 2026-12-26 08:21: "the descriptions saved as well ... long form").
    // The phone asks only to add, never to read his library; the file is the
    // phone's own, so this works with no house in reach. `staged` answers as
    // Photos would, unasked, for the house's own eyes.
    func saveToPhotos(staged: Bool = false) async -> Saving {
        guard let p = painting else { return .failed }
        if staged { return .saved }
        let url = Self.file(p)
        guard FileManager.default.fileExists(atPath: url.path) else { return .failed }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return .refused }
        // The lettered picture is written beside nothing of the shelf's and
        // let go once Photos has it; a picture that would not letter goes bare.
        var lettered: URL?
        if let raw = UIImage(contentsOfFile: url.path), let data = Self.lettered(raw, p) {
            let out = FileManager.default.temporaryDirectory.appendingPathComponent("saved-" + p.key + ".jpg")
            if (try? data.write(to: out, options: .atomic)) != nil { lettered = out }
        }
        defer { if let lettered { try? FileManager.default.removeItem(at: lettered) } }
        let file = lettered ?? url
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, fileURL: file, options: nil)
            }
            return .saved
        } catch {
            return .failed
        }
    }

    // The museum's whole card, the lines a saved picture carries: the title,
    // who made it and who they were, when, of what, by whose gift, and the
    // museum when the credit has not named it.
    static func card(_ p: HouseClient.Painting) -> [(words: String, size: CGFloat, italic: Bool, ink: UIColor)] {
        let bone = UIColor(red: 0.925, green: 0.910, blue: 0.875, alpha: 1)
        let gilt = UIColor(red: 0.820, green: 0.690, blue: 0.420, alpha: 1)
        var lines: [(words: String, size: CGFloat, italic: Bool, ink: UIColor)] = []
        func add(_ words: String?, _ size: CGFloat, italic: Bool = false, ink: UIColor) {
            let w = (words ?? "").plainDashes.trimmingCharacters(in: .whitespacesAndNewlines)
            if !w.isEmpty { lines.append((w, size, italic, ink)) }
        }
        add(p.title ?? "Untitled", 40, italic: true, ink: bone)
        var name = (p.artist ?? "").plainDashes, about: String?
        if let open = name.range(of: " ("), name.hasSuffix(")") {
            about = String(name[open.upperBound...].dropLast())
            name = String(name[..<open.lowerBound])
        }
        add(name, 30, ink: bone)
        add(about, 25, ink: bone.withAlphaComponent(0.88))
        // A year the maker's line has already said ("China, Qing dynasty
        // (1644-1911)", 1644-1911) is not said twice.
        if (p.year ?? "").plainDashes != (about ?? "") { add(p.year, 27, ink: gilt) }
        add(p.medium, 25, ink: bone.withAlphaComponent(0.88))
        add(p.credit, 25, ink: bone.withAlphaComponent(0.88))
        if let source = p.source?.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces),
           source.contains(" "), !(p.credit ?? "").localizedCaseInsensitiveContains(source) {
            add(source, 25, ink: bone.withAlphaComponent(0.88))
        }
        return lines
    }

    // The picture with its card set in the bottom right, flush right, in the
    // serif. The words must read on any ground (Prab: "in case the
    // background is in a color that ends up blurring it"), so three things
    // hold them: a soft dark shade spread from the corner, deeper the paler
    // the paint under it; a dark edge round every letter; and bone ink.
    // Sizes are in the phone frame's pixels (1179 wide) and follow the
    // picture's own width. JPEG bytes; nil when the picture cannot be drawn.
    static func lettered(_ raw: UIImage, _ p: HouseClient.Painting) -> Data? {
        guard let cg = raw.cgImage else { return nil }
        let size = CGSize(width: cg.width, height: cg.height)
        guard size.width > 200, size.height > 200 else { return nil }
        let lines = card(p)
        guard !lines.isEmpty else { return nil }
        let u = size.width / 1179
        let wide = size.width > size.height
        let measure = size.width * (wide ? 0.36 : 0.60)
        let margin = CGSize(width: 58 * u, height: (wide ? 58 : 96) * u)
        let para = NSMutableParagraphStyle()
        para.alignment = .right
        para.lineBreakMode = .byWordWrapping
        para.lineSpacing = 3 * u
        let edge = NSShadow()
        edge.shadowColor = UIColor.black.withAlphaComponent(0.85)
        edge.shadowBlurRadius = 7 * u
        edge.shadowOffset = CGSize(width: 0, height: 1.5 * u)
        let set: [(NSAttributedString, CGSize)] = lines.map { line in
            // Broken by sense, never on a stray word or two (Fit.sense).
            let face = Fit.serif(line.size * u, italic: line.italic)
            let words = Fit.sense(line.words, font: face, width: measure - 2).joined(separator: "\n")
            let text = NSAttributedString(string: words, attributes: [
                .font: face,
                .foregroundColor: line.ink,
                .paragraphStyle: para,
                .shadow: edge,
            ])
            let box = text.boundingRect(with: CGSize(width: measure, height: .greatestFiniteMagnitude),
                                        options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            return (text, CGSize(width: ceil(box.width), height: ceil(box.height)))
        }
        let gap = 9 * u
        let blockH = set.reduce(0) { $0 + $1.1.height } + gap * CGFloat(set.count - 1)
        let blockW = set.map { $0.1.width }.max() ?? measure
        let block = CGRect(x: size.width - margin.width - blockW, y: size.height - margin.height - blockH, width: blockW, height: blockH)

        // How pale the paint under the card is, 0 to 1, from that corner
        // drawn down to one pixel.
        var pale: CGFloat = 0.5
        var px = [UInt8](repeating: 0, count: 4)
        if let corner = cg.cropping(to: block.insetBy(dx: -20 * u, dy: -20 * u).intersection(CGRect(origin: .zero, size: size))),
           let one = CGContext(data: &px, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                               space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) {
            one.interpolationQuality = .medium
            one.draw(corner, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            pale = (0.2126 * CGFloat(px[0]) + 0.7152 * CGFloat(px[1]) + 0.0722 * CGFloat(px[2])) / 255
        }
        let depth = 0.38 + 0.44 * pale   // the shade at its deepest: light on dark paint, heavy on pale

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let drawn = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIImage(cgImage: cg).draw(in: CGRect(origin: .zero, size: size))
            // The shade: an ellipse of dark centred on the corner itself,
            // whole under the words and gone well before the picture's middle.
            let c = ctx.cgContext
            let a = (blockW + margin.width) * 1.9, b = (blockH + margin.height) * 1.9
            let colours = [UIColor.black.withAlphaComponent(depth).cgColor,
                           UIColor.black.withAlphaComponent(depth * 0.86).cgColor,
                           UIColor.black.withAlphaComponent(0).cgColor] as CFArray
            if let fade = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colours, locations: [0, 0.58, 1]) {
                c.saveGState()
                c.translateBy(x: size.width, y: size.height)
                c.scaleBy(x: a, y: b)
                c.drawRadialGradient(fade, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: [])
                c.restoreGState()
            }
            var y = block.minY
            for (text, box) in set {
                text.draw(with: CGRect(x: block.maxX - measure, y: y, width: measure, height: box.height),
                          options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                y += box.height + gap
            }
        }
        return drawn.jpegData(compressionQuality: 0.94)
    }

    // Whether the painting on the wall is yesterday's, kept by the phone.
    var showingYesterday: Bool { painting != nil && painting?.key == yesterday?.key }

    #if targetEnvironment(macCatalyst)
    // The Mac wall's own loop (Prab, 2026-09-27 17:41: "run the full
    // collection on the Mac as well"): each turn asks the house for one fresh
    // work off its whole wide pool, and the last few stay, so a swipe back
    // still finds them; kept on disk, so the wall reopens on the last one.
    @Published private(set) var hung: [HouseClient.Painting] = []
    private var asking = false
    private static let hungFile = folder.appendingPathComponent("hung.json")
    private static let hungKept = 6

    // The house's next work, brought down and hung with the slow crossfade.
    // False when the house does not answer or is asked already.
    @discardableResult
    func hang() async -> Bool {
        guard !asking, let address = Keychain.loadHouseAddress(), !address.isEmpty else { return false }
        asking = true
        defer { asking = false }
        let house = HouseClient(baseAddress: address)
        guard let p = try? await house.wallNext() else { return false }
        if pictures[p.key] == nil, !FileManager.default.fileExists(atPath: Self.file(p).path) {
            guard await fetch(p, from: house) != nil else { return false }
        }
        hung.removeAll { $0.key == p.key }
        hung.append(p)
        // What falls off the end leaves the Mac, unless the shelf holds it.
        while hung.count > Self.hungKept {
            let old = hung.removeFirst()
            guard !shelf.contains(where: { $0.key == old.key }) else { continue }
            pictures[old.key] = nil
            try? FileManager.default.removeItem(at: Self.file(old))
        }
        try? JSONEncoder().encode(hung).write(to: Self.hungFile, options: .atomic)
        await show(p, animated: true)
        return true
    }

    // A turn of the wall: the house's next work, or with the house silent,
    // the next on the wide shelf, fetched once when the wall has none.
    @discardableResult
    func turnWall() async -> Bool {
        guard !asking else { return false }
        if await hang() { return true }
        if shelf.isEmpty { await stock(show: false) }
        return await step(shelfWalk, 1, wrap: true)
    }

    // Back and forth through what the wall has hung; the shelf when it has
    // hung nothing yet.
    private var walk: [HouseClient.Painting] { walkingOwn ? own : hung.isEmpty ? shelfWalk : hung }
    #else
    private var walk: [HouseClient.Painting] { walkingOwn ? own : shelfWalk }
    private var hung: [HouseClient.Painting] { [] }
    #endif

    private var shelfWalk: [HouseClient.Painting] {
        guard let yesterday, !shelf.contains(where: { $0.key == yesterday.key }) else { return shelf }
        return [yesterday] + shelf
    }

    // When the house's shelf has moved on a day, the painting that stood
    // before today's is kept, picture and all, so it is one swipe back. A
    // shelf that has moved further than the phone knew keeps nothing.
    private func keepYesterday(before fresh: [HouseClient.Painting]) {
        guard let old = shelf.first, old.key != fresh[0].key else { return }
        var kept: HouseClient.Painting?
        if let i = shelf.firstIndex(where: { $0.key == fresh[0].key }), i > 0 {
            kept = shelf[i - 1]
        }
        if let k = kept, !FileManager.default.fileExists(atPath: Self.file(k).path) { kept = nil }
        yesterday = kept
        if let kept, let data = try? JSONEncoder().encode(kept) {
            try? data.write(to: Self.yesterdayFile, options: .atomic)
        } else {
            try? FileManager.default.removeItem(at: Self.yesterdayFile)
        }
    }

    private func chosen(in list: [HouseClient.Painting]) -> HouseClient.Painting {
        if let saved = UserDefaults.standard.string(forKey: Self.chosenKey) {
            let parts = saved.split(separator: "|", maxSplits: 1).map(String.init)
            if parts.count == 2, parts[1] == Self.today,
               let p = (list + [yesterday].compactMap { $0 }).first(where: { $0.key == parts[0] }) {
                return p
            }
        }
        return list[0]
    }

    private func show(_ p: HouseClient.Painting, animated: Bool) async {
        painting = p
        var ui = pictures[p.key]
        if ui == nil, let data = try? Data(contentsOf: Self.file(p)), let raw = UIImage(data: data) {
            ui = await Self.prepared(raw)
        }
        if ui == nil, let address = Keychain.loadHouseAddress(), !address.isEmpty {
            ui = await picture(p, from: HouseClient(baseAddress: address))
        }
        guard var ui, painting?.key == p.key else { return }
        hold(ui, for: p.key)
        // For the house's eyes (`--open saved`): the picture as a hold would
        // save it, lettered, so a plate can be taken of the card.
        if Eyes.word?.hasPrefix("saved") == true, let raw = UIImage(contentsOfFile: Self.file(p).path),
           let data = Self.lettered(raw, p), let seen = UIImage(data: data) {
            ui = seen
        }
        #if targetEnvironment(macCatalyst)
        // The wall turns by a slow crossfade: the old picture stays whole
        // under the new one while it comes up, so nothing dips and nothing slides.
        if animated, image != nil {
            under = image
            withAnimation(.easeInOut(duration: 2.6)) { image = ui }
            return
        }
        #endif
        if animated {
            withAnimation(.easeInOut(duration: 0.6)) { image = ui }
        } else {
            image = ui
        }
    }

    // One picture from the house, kept on disk and drawn for the wall.
    private func picture(_ p: HouseClient.Painting, from house: HouseClient) async -> UIImage? {
        guard let data = await fetch(p, from: house), let raw = UIImage(data: data) else { return nil }
        return await Self.prepared(raw)
    }

    // One picture from the house, kept on disk only, for the shelf.
    private func fetch(_ p: HouseClient.Painting, from house: HouseClient) async -> Data? {
        guard let data = try? await house.paintingImage(p), UIImage(data: data) != nil else { return nil }
        try? data.write(to: Self.file(p), options: .atomic)
        return data
    }

    // Whether a kept picture is the phone's frame (1179 by 2556), read from
    // its header without decoding it. On the Mac, the wall's (1920 by 1080);
    // a phone's cut kept while the house had no wall cut comes down again.
    private static func framed(_ url: URL) -> Bool {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let w = props[kCGImagePropertyPixelWidth] as? Double, let h = props[kCGImagePropertyPixelHeight] as? Double,
              w > 0 else { return false }
        #if targetEnvironment(macCatalyst)
        return abs(h / w - 1080.0 / 1920.0) < 0.02
        #else
        return abs(h / w - 2556.0 / 1179.0) < 0.02
        #endif
    }

    // Decoded once, off the main thread, at the size the screen fills with
    // it: a full scan left lazy is decoded and scaled again by every tab
    // that shows it, a stall of a tenth of a second on each tap.
    private static func prepared(_ ui: UIImage) async -> UIImage {
        let screen = UIScreen.main
        let fill = max(screen.bounds.width / ui.size.width, screen.bounds.height / ui.size.height) * 1.04
        guard fill < 1 else { return await ui.byPreparingForDisplay() ?? ui }
        let size = CGSize(width: (ui.size.width * fill).rounded(.up), height: (ui.size.height * fill).rounded(.up))
        return await ui.byPreparingThumbnail(ofSize: CGSize(width: size.width * screen.scale, height: size.height * screen.scale)) ?? ui
    }
}

// The painting itself, drawn once under the whole app, full bleed. While the picture is missing, the gallery wall after hours.
struct Painting: View {
    @EnvironmentObject private var gallery: Gallery
    // A closer look while the painting stands alone: the pinch's scale, from
    // the point the fingers began at.
    var zoom: CGFloat = 1
    var anchor: UnitPoint = .center

    var body: some View {
        Theme.lampBlack
            #if targetEnvironment(macCatalyst)
            .overlay {
                ZStack {
                    if let under = gallery.under { picture(under) }
                    // Each picture its own view, so a turn is one fading in
                    // over the last; the one it replaces goes only once covered.
                    if let image = gallery.image {
                        picture(image)
                            .id(ObjectIdentifier(image))
                            .transition(.asymmetric(insertion: .opacity, removal: .identity))
                    }
                }
            }
            #else
            .overlay {
                if let image = gallery.image {
                    // The house composes each picture for the phone's frame, so
                    // it fills the screen as it came, no offset of our own; a
                    // touch past the edge only, since many scans still carry
                    // their border (a black line, the frame's lip, the page),
                    // until the house trims it before composing.
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .scaleEffect(1.04)
                        .scaleEffect(zoom, anchor: anchor)
                        .transition(.opacity)
                }
            }
            #endif
            .clipped()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private func picture(_ image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .scaleEffect(1.04)
            .scaleEffect(zoom, anchor: anchor)
    }
}

// The painting alone: Home asks for it with a tap on the bare picture, and
// the app puts every page, the bar and the clock away until the next tap.
private struct PaintingAloneKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}

extension EnvironmentValues {
    var paintingAlone: Binding<Bool> {
        get { self[PaintingAloneKey.self] }
        set { self[PaintingAloneKey.self] = newValue }
    }
}

// A screen's own shade over the one painting: soft at the head where a
// screen letters its name, and always at the foot, so the tab bar's bone
// icons read on any picture. It slides with its screen; the picture stays.
// A head that holds keeps its whole dark for that share of its height before
// it dissolves, so a scan's pale border under the letters never shows as a band.
struct PaintedGround: View {
    var head: CGFloat = 0
    var headShade: Double = 0.6
    var headHold: Double = 0
    var foot: CGFloat = 200
    var footShade: Double = 0.7

    var body: some View {
        Color.clear
            .overlay(alignment: .top) {
                if head > 0 {
                    LinearGradient(stops: [.init(color: .black.opacity(headShade), location: 0),
                                           .init(color: .black.opacity(headShade), location: headHold),
                                           .init(color: .black.opacity(headShade / 2), location: (headHold + 1) / 2),
                                           .init(color: .clear, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: head)
                }
            }
            .overlay(alignment: .bottom) {
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black.opacity(footShade), location: 0.6)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: foot)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

extension View {
    // The densest text sits on a small plaque: bone or lamp black, a gilt
    // hairline at its edge, the picture seen around it. No shadow: it stands
    // by its hairline, the way a label stands on a gallery wall.
    func plaque(radius: CGFloat = 14) -> some View {
        background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Theme.plaque.opacity(0.97))
        }
        .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Theme.gilt.opacity(0.55), lineWidth: 0.5))
    }
}

extension String {
    // The house's own rule: no long dashes on its screens, even in a museum's label.
    var plainDashes: String {
        replacingOccurrences(of: "\u{2013}", with: "-").replacingOccurrences(of: "\u{2014}", with: ", ")
    }
}

import CryptoKit
import ImageIO
import SwiftUI
import UIKit

// The letter's pictures, kept on the phone with the issue they came in
// (his word, 2026-12-04: "took a while to load"). Each is brought down once
// when the issue is read, cut to the page's size, and its shape written
// beside it, so the page holds the picture's true room before it is drawn
// and never jumps; and so the letter opens with its pictures out of the
// house's reach. A picture on a white ground is marked, so the dark page
// can hang it on a soft mat. The house names each picture; it is asked for
// over https with no cookies and nothing of his sent, or of the house itself.
@MainActor final class LetterPictures: ObservableObject {
    static let shared = LetterPictures()

    struct Shape: Codable, Equatable {
        let w: Double
        let h: Double
        // Mostly white at its edges: an engraving, a diagram, a page.
        let pale: Bool

        var ratio: CGFloat { h > 0 ? CGFloat(w / h) : 1.5 }
    }

    @Published private(set) var shapes: [String: Shape]

    private static let folder = Kept.folder("letter-pictures")
    private static let index = folder.appendingPathComponent("shapes.json")
    private var bringing: Set<String> = []
    private let drawn = NSCache<NSString, UIImage>()

    nonisolated private static let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 20
        config.httpShouldSetCookies = false
        return URLSession(configuration: config)
    }()

    private init() {
        shapes = (try? Data(contentsOf: Self.index)).flatMap { try? JSONDecoder().decode([String: Shape].self, from: $0) } ?? [:]
        drawn.countLimit = 12
    }

    // A picture's own name on the phone, from its address.
    nonisolated static func name(_ address: String) -> String {
        SHA256.hash(data: Data(address.utf8)).prefix(10).map { String(format: "%02x", $0) }.joined()
    }

    private static func file(_ name: String) -> URL { folder.appendingPathComponent(name + ".jpg") }

    func shape(_ address: String) -> Shape? { shapes[Self.name(address)] }

    // The picture drawn, from the phone's copy; brought down first when the
    // phone has none yet. Nil when it cannot be had.
    func picture(_ address: String) async -> UIImage? {
        let name = Self.name(address)
        if let held = drawn.object(forKey: name as NSString) { return held }
        if shapes[name] == nil { await bring([address]) }
        guard shapes[name] != nil else { return nil }
        let file = Self.file(name)
        let ui = await Task.detached(priority: .userInitiated) { () -> UIImage? in
            guard let raw = UIImage(contentsOfFile: file.path) else { return nil }
            return await raw.byPreparingForDisplay() ?? raw
        }.value
        if let ui { drawn.setObject(ui, forKey: name as NSString) }
        return ui
    }

    // Every picture of an issue, one after another, quietly.
    func bring(_ addresses: [String]) async {
        for address in addresses {
            let name = Self.name(address)
            guard shapes[name] == nil, !bringing.contains(name), let url = Self.allowed(address) else { continue }
            bringing.insert(name)
            let file = Self.file(name)
            let shape = await Task.detached(priority: .utility) { await Self.fetch(url, to: file) }.value
            bringing.remove(name)
            guard let shape else { continue }
            shapes[name] = shape
            if let data = try? JSONEncoder().encode(shapes) { try? data.write(to: Self.index, options: .atomic) }
        }
    }

    // What no kept issue names any more leaves the phone.
    func keep(only addresses: [String]) {
        let names = Set(addresses.map(Self.name))
        let gone = shapes.keys.filter { !names.contains($0) }
        guard !gone.isEmpty else { return }
        for name in gone {
            shapes[name] = nil
            try? FileManager.default.removeItem(at: Self.file(name))
        }
        if let data = try? JSONEncoder().encode(shapes) { try? data.write(to: Self.index, options: .atomic) }
    }

    // A picture anywhere over https, or one the house itself serves.
    private static func allowed(_ address: String) -> URL? {
        guard let url = URL(string: address) else { return nil }
        if url.scheme == "https" { return url }
        guard let house = Keychain.loadHouseAddress(), !house.isEmpty,
              let mine = HouseClient(baseAddress: house).url("/") else { return nil }
        return url.host == mine.host ? url : nil
    }

    // Brought down, drawn once on white at no more than the page needs,
    // written as a JPEG, and its shape read: how wide, how tall, how pale.
    nonisolated private static func fetch(_ url: URL, to file: URL) async -> Shape? {
        var request = URLRequest(url: url)
        request.setValue("chintan-ios", forHTTPHeaderField: "User-Agent")
        guard let (data, response) = try? await session.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1500,
        ]
        guard let cut = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              cut.width > 0, cut.height > 0 else { return nil }
        let size = CGSize(width: cut.width, height: cut.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let flat = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIImage(cgImage: cut).draw(in: CGRect(origin: .zero, size: size))
        }
        guard let jpeg = flat.jpegData(compressionQuality: 0.86) else { return nil }
        do { try jpeg.write(to: file, options: .atomic) } catch { return nil }
        return Shape(w: Double(cut.width), h: Double(cut.height), pale: pale(flat))
    }

    // Whether the picture's rim is nearly white: drawn small, the outer ring
    // of points read, pale when most of them are.
    nonisolated private static func pale(_ image: UIImage) -> Bool {
        let side = 24
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
        context.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let raw = context.data else { return false }
        let points = raw.bindMemory(to: UInt8.self, capacity: side * side * 4)
        var rim = 0
        var white = 0
        for y in 0..<side {
            for x in 0..<side where x < 2 || y < 2 || x >= side - 2 || y >= side - 2 {
                let at = (y * side + x) * 4
                let light = (Int(points[at]) * 3 + Int(points[at + 1]) * 6 + Int(points[at + 2])) / 10
                rim += 1
                if light > 228 { white += 1 }
            }
        }
        return rim > 0 && white * 10 >= rim * 7
    }
}

// One picture on the letter's page: its true room held from the first
// layout, the picture faded in from the phone's copy. On the dark page a
// white-ground picture hangs on a soft mat, its white taken down to the
// mat's own tone, so an engraving reads as a plate and not as a lamp.
struct LetterPicture: View {
    let address: String
    // No taller than this; a tall picture then stands narrower.
    var most: CGFloat = 460

    @ObservedObject private var pictures = LetterPictures.shared
    @Environment(\.colorScheme) private var scheme
    @State private var image: UIImage?

    private static let mat = Color(red: 0.74, green: 0.72, blue: 0.67)

    var body: some View {
        let shape = pictures.shape(address)
        let matted = scheme == .dark && shape?.pale == true
        ZStack {
            if matted { Self.mat }
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .blendMode(matted ? .multiply : .normal)
                    .padding(matted ? 8 : 0)
                    .transition(.opacity)
            } else if !matted {
                Theme.ink.opacity(0.06)
            }
        }
        .aspectRatio(shape?.ratio ?? 1.5, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .frame(maxHeight: most)
        .task(id: shape) {
            guard image == nil else { return }
            let ui = await pictures.picture(address)
            withAnimation(.easeOut(duration: 0.25)) { image = ui }
        }
        .accessibilityHidden(true)
    }
}

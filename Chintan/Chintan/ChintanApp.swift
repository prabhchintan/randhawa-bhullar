import SwiftUI
import WidgetKit

@main
struct ChintanApp: App {
    init() {
        Theme.apply()
        // Launch arguments, for the house's own eyes: the simulator on yantar
        // launches the app with the house address and the state to show, then
        // takes a picture of it. A phone never passes these.
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--house"), i + 1 < args.count {
            Keychain.override = args[i + 1]
        }
        // As if typed in Settings, so the widget's eyes can see it follow.
        if let i = args.firstIndex(of: "--typed"), i + 1 < args.count, !args[i + 1].isEmpty {
            Keychain.saveHouseAddress(args[i + 1])
            WidgetCenter.shared.reloadAllTimelines()
        }
        // An address typed before the widget shared it is moved into the
        // shared group once, so the widget reads the house the app does.
        Keychain.keepAfterFirstUnlock()
        if args.contains("--hitches") {
            HitchMeter.shared.start()
        }
        // Made at launch, so a wake for a move or for Health finds its delegate.
        // The phone's senses are the phone's: the Mac is a wall and tells the
        // house nothing of where, how or what.
        #if !targetEnvironment(macCatalyst)
        _ = Whereabouts.shared
        _ = PhoneWord.shared
        _ = Health.shared
        _ = Motion.shared
        _ = Metrics.shared
        Wakes.register()
        Wakes.ask()
        #endif
    }

    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            // The phone is Home over the painting; the Mac is a wall.
            #if targetEnvironment(macCatalyst)
            WallRoot()
            #else
            Shell()
            #endif
        }
        .onChange(of: phase) { _, now in
            #if targetEnvironment(macCatalyst)
            if now == .active { Wall.fill() }
            #else
            if now == .active {
                Whereabouts.shared.freshen()
                Health.shared.freshen()
                Motion.shared.freshen()
                Metrics.shared.freshen()
                // The widget hangs a fresh work each time the app is opened.
                WidgetCenter.shared.reloadAllTimelines()
            }
            PhoneWord.shared.scene(now)
            if now == .background { Wakes.ask() }
            #endif
        }
        #if targetEnvironment(macCatalyst)
        .commands { WallMenu() }
        #endif
    }
}

// The hitch meter, for the walk only (launched with --hitches; a phone never
// is). The simulator has no Instruments hitches, so the app times its own
// frames: a frame that lands more than half a frame late is a hitch, and its
// lateness is written with the wall clock to Caches/hitches.tsv.
final class HitchMeter: NSObject {
    static let shared = HitchMeter()
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    private var file: FileHandle?

    func start() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let url = caches.appendingPathComponent("hitches.tsv")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        file = try? FileHandle(forWritingTo: url)
        let link = CADisplayLink(target: self, selector: #selector(frame(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func frame(_ link: CADisplayLink) {
        defer { last = link.timestamp }
        guard last > 0, link.duration > 0 else { return }
        let late = (link.timestamp - last) - link.duration
        guard late > link.duration / 2 else { return }
        let line = String(format: "%.3f\t%.1f\n", Date().timeIntervalSince1970, late * 1000)
        file?.write(Data(line.utf8))
    }
}

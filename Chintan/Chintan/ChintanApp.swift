import SwiftUI
import WidgetKit

@main
struct ChintanApp: App {
    init() {
        Theme.apply()
        // Launch arguments, for the house's own eyes: the simulator on yantar
        // launches the app with the house address and the tab to show, then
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
            ContentView()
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
                // And the feed is read again, so it opens on new rows.
                Task { await FeedStore.shared.freshen() }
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

#if targetEnvironment(macCatalyst)
// The wall's one setting, in the menu bar that comes down over the full
// screen: how often it turns to the next painting.
struct WallMenu: Commands {
    @AppStorage(WallPace.key) private var minutes = WallPace.standard

    var body: some Commands {
        CommandMenu("Wall") {
            Picker("Turn Every", selection: $minutes) {
                ForEach(WallPace.choices, id: \.self) { m in
                    Text(m == 60 ? "1 Hour" : "\(m) Minutes").tag(m)
                }
            }
        }
    }
}
#endif

#if targetEnvironment(macCatalyst)
// The Mac is a wall: no title, no toolbar, and the window full screen on
// launch, so the menu bar and the Dock step away and the painting is the room.
// Catalyst has no word for full screen of its own; AppKit's window is asked
// by name, once.
@MainActor
enum Wall {
    private static var filled = false

    static func fill() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            scene.titlebar?.titleVisibility = .hidden
            scene.titlebar?.toolbar = nil
        }
        guard !filled, !ProcessInfo.processInfo.arguments.contains("--windowed") else { return }
        filled = true
        // The window is made a beat after the scene says it is active.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            guard let app = (NSClassFromString("NSApplication") as? NSObject.Type)?.value(forKey: "sharedApplication") as? NSObject,
                  let windows = app.value(forKey: "windows") as? [NSObject] else { return }
            for window in windows where (window.value(forKey: "canBecomeMainWindow") as? Bool) == true {
                let mask = (window.value(forKey: "styleMask") as? UInt) ?? 0
                if mask & (1 << 14) == 0 { window.perform(NSSelectorFromString("toggleFullScreen:"), with: nil) }
            }
        }
        if ProcessInfo.processInfo.arguments.contains("--say-window") { say(); hearPhotos() }
    }

    // For the house's eyes (`--say-window`, wall.sh only): yantar's display
    // could not be photographed when the sprint ran unattended (sprint 57,
    // "could not create image from display"), so on SIGUSR1 the wall draws
    // its own window and says it on standard output, one line, "wall-photo"
    // and a base64 JPEG. It is the wall's drawing of itself, not the screen.
    private static var photoSource: DispatchSourceSignal?

    private static func hearPhotos() {
        signal(SIGUSR1, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        source.setEventHandler { MainActor.assumeIsolated { photograph() } }
        source.resume()
        photoSource = source
    }

    private static func photograph() {
        let window = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.windows.first { $0.isKeyWindow } ?? ($0 as? UIWindowScene)?.windows.first }
            .first
        guard let window, window.bounds.width > 0 else {
            print("wall-photo none"); fflush(stdout); return
        }
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { context in
            if !window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) {
                window.layer.render(in: context.cgContext)
            }
        }
        guard let jpeg = image.jpegData(compressionQuality: 0.85) else {
            print("wall-photo none"); fflush(stdout); return
        }
        print("wall-photo", jpeg.base64EncodedString())
        fflush(stdout)
    }

    // For the house's eyes (`--say-window`, wall.sh only): twice a second the
    // wall writes Caches/wall-state, "full" when its window is full screen,
    // in front and on the space in view, "window" when it is up but not that.
    // The runner cannot read the window server's list, so the wall says it.
    // It says it on its standard output too, one line at each change, since
    // the runner is not let into the wall's container either (2026-09-27:
    // "NO WINDOW" over a photograph full of the wall); `open --stdout` hands
    // that line to a file the runner owns.
    private static func say() {
        let file = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("wall-state")
        Task { @MainActor in
            var said = ""
            while true {
                var state = "window"
                if let app = (NSClassFromString("NSApplication") as? NSObject.Type)?.value(forKey: "sharedApplication") as? NSObject,
                   (app.value(forKey: "isActive") as? Bool) == true,
                   let windows = app.value(forKey: "windows") as? [NSObject] {
                    let full = windows.contains { w in
                        ((w.value(forKey: "styleMask") as? UInt) ?? 0) & (1 << 14) != 0
                            && (w.value(forKey: "isOnActiveSpace") as? Bool) == true
                            && (w.value(forKey: "isVisible") as? Bool) == true
                    }
                    if full { state = "full" }
                }
                try? Data(state.utf8).write(to: file, options: .atomic)
                if state != said {
                    said = state
                    print("wall-state", state)
                    fflush(stdout)
                }
                try? await Task.sleep(for: .seconds(0.5))
            }
        }
    }
}
#endif

// The hitch meter, for the walk only (launched with --hitches; a phone never
// is). The simulator has no Instruments hitches, so the app times its own
// frames: a frame that lands more than half a frame late is a hitch, and its
// lateness is written with the wall clock to Caches/hitches.tsv. walk.sh
// sums them over each gesture the walk logs, the hitch time ratio in ms per s.
final class HitchMeter: NSObject {
    static let shared = HitchMeter()
    static let feed = Notification.Name("chintan.selfwalk.feed")
    static let board = Notification.Name("chintan.selfwalk.board")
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

    // The walk with no hand (launched with --hitches --self-walk, by walk.sh
    // through simctl, never a test): the app turns its own pages the way a
    // tap on the bar does and logs each window beside the frames, so the
    // numbers hold the app's own cost alone. A test's hand reads the whole
    // accessibility tree on the main thread at every gesture; a phone's never does.
    @MainActor func walk(turn: @escaping (Tab) -> Void) async {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let url = caches.appendingPathComponent("self-steps.tsv")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let log = try? FileHandle(forWritingTo: url)
        func window(_ name: String, _ body: () async -> Void) async {
            let start = Date().timeIntervalSince1970
            await body()
            try? await Task.sleep(for: .seconds(0.8))
            let line = String(format: "%.3f\t%.3f\t%@\n", start, Date().timeIntervalSince1970, name)
            log?.write(Data(line.utf8))
        }
        try? await Task.sleep(for: .seconds(6))
        await window("rest, no hand") { try? await Task.sleep(for: .seconds(3)) }
        await window("tabs, no hand") {
            for _ in 0..<3 {
                for t in [Tab.board, .mirror, .jharokha] {
                    turn(t)
                    try? await Task.sleep(for: .seconds(0.6))
                }
            }
        }
        await window("neighbours, no hand") {
            for _ in 0..<3 {
                for t in [Tab.board, .jharokha] {
                    turn(t)
                    try? await Task.sleep(for: .seconds(0.6))
                }
            }
        }
        // The feed's pane risen from Home and let go, by the meter's own hand.
        await window("feed open, no hand") {
            NotificationCenter.default.post(name: HitchMeter.feed, object: true)
            try? await Task.sleep(for: .seconds(2.5))
        }
        NotificationCenter.default.post(name: HitchMeter.feed, object: false)
        try? await Task.sleep(for: .seconds(1.5))
        // The Board scrolled to its foot and back, by the meter's own hand,
        // about 27 s in (`see.sh --hitches --sample --at 27` catches it).
        turn(.board)
        try? await Task.sleep(for: .seconds(1.5))
        await window("board scroll, no hand") {
            for _ in 0..<2 {
                NotificationCenter.default.post(name: HitchMeter.board, object: true)
                try? await Task.sleep(for: .seconds(1.4))
                NotificationCenter.default.post(name: HitchMeter.board, object: false)
                try? await Task.sleep(for: .seconds(1.4))
            }
        }
        try? log?.close()
        FileManager.default.createFile(atPath: caches.appendingPathComponent("self-done").path, contents: nil)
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

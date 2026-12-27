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
        // Made at launch, so a wake for a move or for Health finds its delegate.
        // The phone's senses are the phone's: the Mac is a wall and tells the
        // house nothing of where, how or what.
        #if !targetEnvironment(macCatalyst)
        _ = Whereabouts.shared
        _ = PhoneWord.shared
        _ = Health.shared
        _ = Motion.shared
        _ = Metrics.shared
        // A notice tapped or marked done while the app was shut finds its hearer.
        _ = Push.shared
        Wakes.register()
        Wakes.ask()
        #endif
    }

    @Environment(\.scenePhase) private var phase
    #if !targetEnvironment(macCatalyst)
    @UIApplicationDelegateAdaptor(PhoneDelegate.self) private var phone
    #endif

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
                Task { await Push.shared.freshen() }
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

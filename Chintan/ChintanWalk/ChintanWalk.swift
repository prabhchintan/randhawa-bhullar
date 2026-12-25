import XCTest

// The walk: the house's hands on the shell. One scripted pass through the
// app the way a thumb would take it, against the stand-in house (standin.py,
// frozen and invented bodies), never the real one: Home from the kept copy
// with the house away; the letter opened, read down, a piece marked More and
// Keep, closed and found again where it was left; the letter before; the
// visitors and one person; the line's plaque and a mark on it; the label's
// card, the painting kept, Settings and Done; the painting alone and back;
// the widget's link; the TODAY row, one that opens nothing and one that opens its page.
// Every check is a line in results.tsv (PASS or FAIL, its name, what was
// seen) and a picture is taken at each step.
//
// Run by scripts/walk.sh, which passes WALK_OUT (where the pictures and the
// results go), CHINTAN_HOUSE (the stand-in's address) and WALK_HEARD (the
// stand-in's log, whose side files steer it) through the test runner.
final class ChintanWalk: XCTestCase {
    private var app: XCUIApplication!
    private var out: URL!
    private var heard = ""
    private var house = ""
    private var results: FileHandle?
    private var shots = 0

    override func setUpWithError() throws {
        continueAfterFailure = true
        let env = ProcessInfo.processInfo.environment
        out = URL(fileURLWithPath: env["WALK_OUT"] ?? NSTemporaryDirectory() + "walk")
        heard = env["WALK_HEARD"] ?? ""
        house = env["CHINTAN_HOUSE"] ?? ""
        try FileManager.default.createDirectory(at: out.appendingPathComponent("shots"), withIntermediateDirectories: true)
        let url = out.appendingPathComponent("results.tsv")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        results = try FileHandle(forWritingTo: url)
        app = XCUIApplication()
    }

    override func tearDown() {
        try? results?.close()
    }

    func testWalk() throws {
        // Home, from the house.
        steer("home", "typical")
        open(at: house)
        check("home: the line is set", el("line").waitForExistence(timeout: 20), el("line").label)
        for row in ["letter", "visitors", "today"] {
            check("home: the \(row) row is set", el(row).waitForExistence(timeout: 8), el(row).label)
        }
        check("home: the painting's label is set", el("label").waitForExistence(timeout: 12), el("label").label)
        check("home: the letter row is a button", el("letter").elementType == .button, "type \(el("letter").elementType.rawValue)")
        pause(2)
        shot("home")

        // The same phone again with the house away: Home is the kept copy.
        open(at: "127.0.0.1:9")
        check("away: the line stands from the kept copy", el("line").waitForExistence(timeout: 6), el("line").label)
        check("away: the rows stand from the kept copy",
              el("letter").waitForExistence(timeout: 3) && el("visitors").exists && el("today").exists, "")
        shot("home-away")
        open(at: house)
        _ = el("line").waitForExistence(timeout: 20)
        pause(2)

        // The letter: opened, read down, a piece marked, closed, found again.
        el("letter").tap()
        check("letter: opens from its row", el("letter close").waitForExistence(timeout: 8), el("masthead").label)
        pause(2)
        shot("letter")
        var more = hittable("mark more")
        var down = 0
        while more == nil && down < 10 {
            app.swipeUp()
            pause(0.6)
            down += 1
            more = hittable("mark more")
        }
        check("letter: a piece has its marks", more != nil, "")
        if let more {
            more.tap()
            pause(0.6)
            check("letter: More is given", hittable("mark more", selected: true) != nil, "")
        }
        if let keep = hittable("mark keep") {
            keep.tap()
            pause(0.6)
            let kept = hittable("mark keep", selected: true)
            check("letter: Keep is given and says Kept", kept != nil, kept?.label ?? "")
        } else {
            check("letter: Keep is given and says Kept", false, "no Keep on the screen")
        }
        shot("letter-marked")
        app.swipeUp()
        pause(1.2)
        let place = el("letter place").exists ? el("letter place").label : ""
        check("letter: says how far along", !place.isEmpty, place)
        shot("letter-read")
        el("letter close").tap()
        check("letter: Home closes it", el("line").waitForExistence(timeout: 6) && waitHittable(el("letter")), "")
        el("letter").tap()
        _ = el("letter close").waitForExistence(timeout: 8)
        pause(2.5)
        let again = el("letter place").exists ? el("letter place").label : ""
        check("letter: reopens where it was left", !place.isEmpty && again == place, "left at \(place), back at \(again)")
        shot("letter-reopened")

        // Down to the end, and the letter before.
        var turn = el("letter turn")
        var swipes = 0
        while swipes < 16 && !(turn.exists && turn.isHittable) {
            app.swipeUp(velocity: .fast)
            swipes += 1
            turn = el("letter turn")
        }
        pause(0.8)
        shot("letter-end")
        check("letter: ends on the way to the one before", turn.exists && turn.isHittable, turn.exists ? turn.label : "")
        if turn.exists && turn.isHittable {
            turn.tap()
            pause(2)
            let head = el("masthead")
            check("letter: the one before opens at its head", head.waitForExistence(timeout: 5) && head.label.contains("No. 64"), head.label)
            shot("letter-before")
        }
        el("letter close").tap()
        check("letter: closes from an older issue", waitHittable(el("letter")), "")

        // The visitors: the book, one person, back, closed.
        el("visitors").tap()
        let headline = el("book headline")
        check("visitors: the book opens with its sentence", headline.waitForExistence(timeout: 8), headline.label)
        pause(1.5)
        shot("book")
        let person = el("visitor")
        check("visitors: people are listed", person.waitForExistence(timeout: 6), person.label)
        if person.exists {
            person.tap()
            check("visitors: a person opens", el("book back").waitForExistence(timeout: 5), "")
            pause(1.5)
            shot("person")
            el("book back").tap()
            check("visitors: back to the book", headline.waitForExistence(timeout: 5), "")
        }
        // The sheet is let go with a drag down from its head.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.14))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        if !waitHittable(el("letter"), 3) { app.swipeDown(velocity: .fast) }
        check("visitors: the sheet closes", waitHittable(el("letter")), "")

        // The line: its plaque, a mark, folded again.
        el("line").tap()
        pause(0.8)
        let lineMore = hittable("mark more")
        check("line: opens on its plaque with its marks", lineMore != nil, "")
        shot("line")
        if let lineMore {
            lineMore.tap()
            pause(0.6)
            check("line: More is given", hittable("mark more", selected: true) != nil, "")
            hittable("mark more", selected: true)?.tap()
        }
        el("painting").tap()
        pause(1)
        check("line: a tap on the picture folds it", hittable("mark more") == nil, "")

        // The label: the museum's card, the painting kept, Settings, Done.
        el("label").press(forDuration: 0.9)
        check("label: a hold opens the museum's card", el("label keep").waitForExistence(timeout: 4), "")
        shot("label")
        if el("label keep").exists {
            el("label keep").tap()
            pause(2.5)
            check("label: Keep reaches the house", said("POST /v1/keep"), "")
            shot("label-kept")
        }
        pause(2.5)
        el("label").press(forDuration: 0.9)
        if el("settings").waitForExistence(timeout: 4) {
            el("settings").tap()
            check("settings: opens from the card", el("done").waitForExistence(timeout: 5), "")
            check("settings: the address field is named", el("address").exists, el("address").label)
            pause(1)
            shot("settings")
            el("done").tap()
            check("settings: Done closes it", waitHittable(el("letter")), "")
        } else {
            check("settings: opens from the card", false, "no Settings on the card")
        }

        // The painting alone, by two taps, and back by one.
        el("painting").doubleTap()
        check("alone: two taps leave the painting alone", el("alone").waitForExistence(timeout: 4) && !el("letter").isHittable, "")
        pause(1)
        shot("alone")
        el("alone").tap()
        check("alone: a tap brings Home back", waitHittable(el("letter")), "")

        // The widget's link, followed from the painting alone: it lands on
        // Home, with the widget's work on the wall.
        el("painting").doubleTap()
        _ = el("alone").waitForExistence(timeout: 4)
        if let link = URL(string: "chintan://painting/cma-152832") { app.open(link) }
        let landed = waitHittable(el("letter"), 8)
        pause(1.5)
        check("widget: its link lands on Home, its work on the wall", landed && el("label").label.contains("River Landscape"), el("label").label)
        shot("widget-link")

        // TODAY: a thing due opens nothing and breaks nothing.
        el("today").tap()
        pause(1.5)
        check("today: a due row opens nothing and Home stands",
              app.state == .runningForeground && el("line").isHittable && !el("letter close").exists && !el("done").exists,
              el("today").label)
        // A talk opens its page: the same Home with a day that carries one.
        steer("home", "long")
        open(at: house)
        _ = el("today").waitForExistence(timeout: 20)
        pause(3)
        shot("home-long")
        check("today: a talk's row is a button", el("today").elementType == .button, el("today").label)
        el("today").tap()
        let left = app.wait(for: .runningBackground, timeout: 12) || app.wait(for: .runningBackgroundSuspended, timeout: 3)
        check("today: a row with a page opens it", left, "the app's state \(app.state.rawValue)")
        pause(1)
        shot("today-opened")
        app.activate()
        check("today: Home is there on the way back", el("line").waitForExistence(timeout: 10), "")
        steer("home", "typical")
    }

    // The app opened afresh at an address, on the fixtures' own day; the
    // hold on the painting alone files nothing (`--keep-staged`).
    private func open(at address: String) {
        app.terminate()
        app.launchArguments = ["--house", address, "--today", "2026-12-25", "--keep-staged"]
        app.launch()
    }

    private func el(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    // The first thing of that name a thumb could reach now, given or not.
    private func hittable(_ id: String, selected: Bool? = nil) -> XCUIElement? {
        let all = app.descendants(matching: .any).matching(identifier: id)
        for n in 0..<min(all.count, 12) {
            let one = all.element(boundBy: n)
            if one.exists, one.isHittable, selected == nil || one.isSelected == selected { return one }
        }
        return nil
    }

    private func waitHittable(_ element: XCUIElement, _ seconds: TimeInterval = 6) -> Bool {
        let until = Date().addingTimeInterval(seconds)
        while Date() < until {
            if element.exists && element.isHittable { return true }
            pause(0.25)
        }
        return false
    }

    // A small file beside the stand-in's log, which it reads at each ask.
    private func steer(_ name: String, _ word: String) {
        guard !heard.isEmpty else { return }
        try? Data((word + "\n").utf8).write(to: URL(fileURLWithPath: heard + "." + name))
    }

    // Whether the stand-in was asked this.
    private func said(_ ask: String) -> Bool {
        guard let log = try? String(contentsOfFile: heard, encoding: .utf8) else { return false }
        return log.contains(ask)
    }

    private func check(_ name: String, _ ok: Bool, _ seen: String) {
        let line = "\(ok ? "PASS" : "FAIL")\t\(name)\t\(seen.replacingOccurrences(of: "\n", with: " ").prefix(90))\n"
        results?.write(Data(line.utf8))
        XCTAssertTrue(ok, name)
        if !ok { shot("failed-" + name.replacingOccurrences(of: ": ", with: "-").replacingOccurrences(of: " ", with: "-")) }
    }

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    private func shot(_ name: String) {
        shots += 1
        let file = out.appendingPathComponent("shots").appendingPathComponent(String(format: "%02d-%@.png", shots, name))
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: file)
    }
}

// The audit: Apple's own accessibility audit (iOS 17) on every surface of
// the shell: contrast, dynamic type, hit targets, element descriptions,
// clipped text. Each finding is a line in audit.tsv (screen, appearance,
// kind, element, what is wrong), not a failure, so the audit runs whole and
// walk.sh prints the list. walk.sh runs it once light and once dark, passing
// AUDIT_LOOK. Zero findings is the bar.
final class ChintanAudit: XCTestCase {
    private var app: XCUIApplication!
    private var log: FileHandle?
    private var waived: FileHandle?
    private var look = "light"
    private var out = URL(fileURLWithPath: NSTemporaryDirectory())

    override func setUpWithError() throws {
        continueAfterFailure = true
        let env = ProcessInfo.processInfo.environment
        look = env["AUDIT_LOOK"] ?? "light"
        out = URL(fileURLWithPath: env["WALK_OUT"] ?? NSTemporaryDirectory() + "walk")
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        log = try Self.append(out.appendingPathComponent("audit.tsv"))
        waived = try Self.append(out.appendingPathComponent("audit-waived.tsv"))
        app = XCUIApplication()
        app.launchArguments = ["--house", env["CHINTAN_HOUSE"] ?? "", "--today", "2026-12-25"]
    }

    override func tearDown() {
        try? log?.close()
        try? waived?.close()
    }

    // Light and dark each add to the same list.
    private static func append(_ url: URL) throws -> FileHandle {
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: nil)
        }
        let file = try FileHandle(forWritingTo: url)
        try file.seekToEnd()
        return file
    }

    private func el(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    func testAudit() throws {
        app.launch()
        XCTAssertTrue(el("line").waitForExistence(timeout: 20))
        Thread.sleep(forTimeInterval: 4)
        audit("home")

        el("letter").tap()
        if el("letter close").waitForExistence(timeout: 8) {
            Thread.sleep(forTimeInterval: 2)
            audit("letter")
            app.swipeUp()
            app.swipeUp()
            Thread.sleep(forTimeInterval: 1)
            audit("letter, a piece")
            el("letter close").tap()
            Thread.sleep(forTimeInterval: 1.5)
        }

        el("visitors").tap()
        if el("book headline").waitForExistence(timeout: 8) {
            Thread.sleep(forTimeInterval: 1.5)
            audit("book")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.14))
                .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
            Thread.sleep(forTimeInterval: 1.5)
        }

        el("label").press(forDuration: 0.9)
        if el("settings").waitForExistence(timeout: 4) {
            audit("home, the label's card")
            el("settings").tap()
            if el("done").waitForExistence(timeout: 5) {
                Thread.sleep(forTimeInterval: 1)
                audit("settings")
            }
        }
    }

    // Findings waived by name, each against the plates, never silently: they
    // go to audit-waived.tsv with the reason, and walk.sh counts them.
    // - contrast on Home: the audit samples the painting around the letters,
    //   not the shade under them; the legend is read on a pale and on a dark
    //   work in the plates (home@pale, home@dark).
    // - dynamic type on Home: Home grows to the largest standard size and
    //   holds there by design, so the legend never takes the painting; read
    //   at that size in the plates (home+large).
    private static func waiver(_ type: XCUIAccessibilityAuditType, on screen: String) -> String? {
        if type == .contrast, screen.hasPrefix("home") {
            return "samples the painting, not the shade under the letters; read in the pale and dark plates"
        }
        if type == .dynamicType, screen.hasPrefix("home") {
            return "Home holds at the largest standard size by design; read at that size in the plates"
        }
        return nil
    }

    private func audit(_ screen: String) {
        do {
            try app.performAccessibilityAudit { issue in
                let who = issue.element.map { el -> String in
                    let name = el.label.isEmpty ? el.identifier : el.label
                    let f = el.frame
                    return "\(el.elementType.rawValue):\(name.prefix(40)) @\(Int(f.minX)),\(Int(f.minY)) \(Int(f.width))x\(Int(f.height))"
                } ?? "-"
                // The long word too, so a finding names what it measured.
                let what = (issue.compactDescription + ": " + issue.detailedDescription)
                    .replacingOccurrences(of: "\n", with: " ")
                let line = "\(screen)\t\(self.look)\t\(Self.kind(issue.auditType))\t\(who)\t\(what)"
                if let why = Self.waiver(issue.auditType, on: screen) {
                    self.waived?.write(Data("\(line)\twaived: \(why)\n".utf8))
                } else {
                    self.log?.write(Data((line + "\n").utf8))
                }
                return true
            }
        } catch {
            log?.write(Data("\(screen)\t\(look)\taudit\t-\t\(error.localizedDescription)\n".utf8))
        }
    }

    private static func kind(_ type: XCUIAccessibilityAuditType) -> String {
        switch type {
        case .contrast: return "contrast"
        case .dynamicType: return "dynamic type"
        case .hitRegion: return "hit region"
        case .elementDetection: return "element detection"
        case .sufficientElementDescription: return "description"
        case .textClipped: return "text clipped"
        case .trait: return "trait"
        default: return "other \(type.rawValue)"
        }
    }
}

// The widget's eyes (widget.sh): the app opened once, then the simulator's
// own home screen (the widget finds the house by the build's address): the widget
// gallery searched for chintan, each size photographed as the gallery shows
// it, the large one added and photographed standing on the home screen, and
// taken off again so the next look starts from the same screen.
final class ChintanWidgetEyes: XCTestCase {
    private var out: URL!
    private let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    func testGallery() throws {
        continueAfterFailure = true
        let env = ProcessInfo.processInfo.environment
        out = URL(fileURLWithPath: env["WALK_OUT"] ?? NSTemporaryDirectory() + "widget")
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let app = XCUIApplication()
        app.launchArguments = ["--house", env["CHINTAN_HOUSE"] ?? ""]
        // WIDGET_TYPED: the address saved as if typed in Settings, the build's own refusing.
        if let typed = env["CHINTAN_TYPED"], !typed.isEmpty { app.launchArguments += ["--typed", typed] }
        app.launch()
        sleep(6)
        XCUIDevice.shared.press(.home)
        sleep(2)
        tree("home")
        // The first page has no room for the large one, and the simulator's
        // home screen faults when a widget spills onto a new page (its ripple,
        // SBHRippleSimulation); so place it on the page chintan's icon stands on.
        let icon = board.icons["chintan"]
        var turns = 0
        while turns < 3 && !(icon.exists && icon.frame.width > 0 && board.frame.contains(icon.frame)) {
            board.swipeLeft()
            sleep(2)
            turns += 1
        }
        shot("home-before")
        // Into the home screen's edit mode, from an empty spot above the dock.
        board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72)).press(forDuration: 1.6)
        sleep(1)
        let editMenu = board.buttons["Edit Home Screen"]
        if editMenu.exists { editMenu.tap(); sleep(1) }
        let edit = board.buttons["Edit"]
        if edit.waitForExistence(timeout: 4) {
            edit.tap()
            sleep(1)
            let add = board.buttons["Add Widget"]
            if add.waitForExistence(timeout: 3) { add.tap() }
        } else if board.buttons["Add Widget"].exists {
            board.buttons["Add Widget"].tap()
        }
        sleep(2)
        tree("gallery")
        let search = board.searchFields["Search Widgets"]
        guard search.waitForExistence(timeout: 5) else { shot("no-gallery"); return }
        search.tap()
        search.typeText("chintan")
        sleep(2)
        tree("search")
        let found = board.cells.containing(.staticText, identifier: "chintan").firstMatch
        let named = board.staticTexts["chintan"].firstMatch
        if found.exists { found.tap() } else if named.exists { named.tap() } else { shot("not-found"); return }
        // The gallery asks the widget for its snapshot, from the house; let it hang.
        sleep(12)
        tree("sizes")
        shot("gallery-small")
        // The day widget is the bundle's second, one page past the wall's large.
        for size in ["medium", "large", "day"] {
            board.swipeLeft()
            sleep(6)
            shot("gallery-" + size)
        }
        // The system letters it " Add Widget", its plus sign a space.
        let place = board.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch
        guard place.waitForExistence(timeout: 3) else { return }
        // Add Widget faults the simulator's home screen in its drop ripple
        // (SBHRippleSimulation), so the preview is carried out by hand.
        let preview = board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        preview.press(forDuration: 1.2, thenDragTo: board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)))
        sleep(3)
        shot("placed-edit")
        tree("placed-edit")
        XCUIDevice.shared.press(.home)
        sleep(10)
        // The home screen names a widget as an icon whose value begins "Widget".
        let held = board.icons.matching(NSPredicate(format: "identifier == 'chintan' AND value BEGINSWITH 'Widget'")).firstMatch
        // It may land on a later page: walk on until it stands in view.
        var page = 1
        while page < 4 && !(held.exists && held.isHittable) {
            board.swipeLeft()
            sleep(3)
            page += 1
        }
        shot("home-large")
        tree("placed")
        // Off again, so the next look begins on the same home screen.
        if held.exists && held.isHittable {
            held.press(forDuration: 1.6)
            let remove = board.buttons["Remove Widget"]
            if remove.waitForExistence(timeout: 3) {
                remove.tap()
                let sure = board.alerts.buttons["Remove"]
                if sure.waitForExistence(timeout: 3) { sure.tap() }
            }
        }
        XCUIDevice.shared.press(.home)
    }

    private func shot(_ name: String) {
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: out.appendingPathComponent(name + ".png"))
    }

    // What the home screen holds at each step, for when a step misses.
    private func tree(_ name: String) {
        try? Data(board.debugDescription.utf8).write(to: out.appendingPathComponent("tree-" + name + ".txt"))
    }
}

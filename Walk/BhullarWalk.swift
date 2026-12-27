import XCTest

// Bhullar's walk: a memory written through the plus and opened, the five
// scales by swiping, today's gold dot opened at the day scale, and the list
// of memories, and with a painting on the wall its label and the painting
// alone. Bhullar has no menu; its one other control, the envelope,
// leaves for Mail, so the walk does not follow it.
final class BhullarWalk: Eyes {
    func testWalk() throws {
        app.launch()
        let grid = app.descendants(matching: .any).matching(identifier: "grid").firstMatch
        guard grid.waitForExistence(timeout: 10) else {
            see("no-grid")
            note("the grid never came")
            return
        }

        if remember("The walk, looking") {
            pause(1)
            see("memory")
            done()
        }

        // Coarsest first: swipe back to months, then forward through each.
        for _ in 0..<5 where !scale(of: grid).hasPrefix("Month") {
            app.swipeRight()
            pause(0.6)
        }
        for name in ["months", "weeks", "days", "hours", "minutes"] {
            see(name)
            if name == "days" { openToday(grid) }
            if name == "days" { lastYear() }
            app.swipeLeft()
            pause(0.6)
        }

        painting()

        let memories = app.buttons["memories"]
        if memories.waitForExistence(timeout: 3) {
            memories.tap()
            pause(1)
            see("memories")
            done()
        } else {
            note("no memories button")
        }
    }

    /// The day's painting, when the phone holds one: the museum's card on a
    /// hold of its line, then the painting alone on a tap, and back.
    private func painting() {
        let line = app.descendants(matching: .any).matching(identifier: "painting").firstMatch
        guard line.waitForExistence(timeout: 2) else {
            note("no painting on the wall")
            return
        }
        line.press(forDuration: 0.8)
        pause(1)
        see("label")
        let close = app.buttons["label close"]
        guard close.waitForExistence(timeout: 2) else {
            note("the label never rose")
            return
        }
        close.tap()
        pause(0.8)
        line.tap()
        pause(1.2)
        see("alone")
        let alone = app.descendants(matching: .any).matching(identifier: "alone").firstMatch
        if alone.exists { alone.tap() } else { note("the painting never stood alone") }
        pause(1)
    }

    /// Last year's days, when an older memory gives the grid a year to step
    /// back to, then forward again.
    private func lastYear() {
        let back = app.buttons["Previous year"]
        guard back.exists else { return }
        back.tap()
        pause(1)
        see("last-year")
        app.descendants(matching: .any).matching(identifier: "grid").firstMatch.tap()
        pause(1)
        see("last-year-day")
        done()
        app.buttons["Next year"].tap()
        pause(1)
    }

    private func scale(of grid: XCUIElement) -> String {
        (grid.value as? String) ?? ""
    }

    /// Taps today's dot, gold since the memory above, where DotGrid draws it:
    /// the same packing, read from the grid's own value ("Day 273 of 365").
    private func openToday(_ grid: XCUIElement) {
        let words = scale(of: grid).split(separator: " ")
        guard words.count >= 4, let index = Int(words[1]),
              let total = Int(words[3].trimmingCharacters(in: .punctuationCharacters)) else {
            note("could not read the grid: \(scale(of: grid))")
            return
        }
        let size = grid.frame.size
        var columns = 1
        var cell: CGFloat = 0
        for candidate in 1...total {
            let rows = Int((Double(total) / Double(candidate)).rounded(.up))
            let fit = min(size.width / CGFloat(candidate), size.height / CGFloat(rows))
            if fit > cell { cell = fit; columns = candidate }
        }
        let rows = Int((Double(total) / Double(columns)).rounded(.up))
        let x = (size.width - cell * CGFloat(columns)) / 2 + (CGFloat((index - 1) % columns) + 0.5) * cell
        let y = (size.height - cell * CGFloat(rows)) / 2 + (CGFloat((index - 1) / columns) + 0.5) * cell
        grid.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)).tap()
        pause(1)
        see("day")
        done()
    }
}

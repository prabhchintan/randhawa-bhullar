import SwiftUI
import CoreLocation
import MessageUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage("timeScale") private var scaleRaw = TimeScale.days.rawValue
    @ObservedObject private var memoryStore = MemoryStore.shared
    /// Years back from the current one, at the month, week and day scales
    /// only. Not persisted: the app always opens on now, and a year picked
    /// last time would be easy to mistake for a fresh one.
    @State private var yearOffset = 0
    @State private var composing = false
    @State private var showingMemories = false
    @State private var showingMailComposer = false
    @State private var opened: OpenedDot?
    @State private var justSaved: Memory?
    @Environment(\.dynamicTypeSize) private var typeSize
    /// The percentage grows with the words around it instead of staying put
    /// while they swell past it.
    @ScaledMetric(relativeTo: .largeTitle) private var percentSize: CGFloat = 48

    /// Randhawa's moments, read once when the app comes forward rather than
    /// again on every dot tapped. Bhullar never writes them, so a snapshot per
    /// foreground is as fresh as the data can be.
    @State private var moments: [Moment] = []

    /// The day's painting, the ground under the grid. Read from the kept
    /// copy on the first frame; with none on the phone the grid stands on
    /// the plain ground and nothing says so.
    @ObservedObject private var feed = Feed.shared
    @Environment(\.colorScheme) private var scheme
    /// The painting alone: every control gone until the next tap.
    @State private var alone = false
    /// The museum's card, raised by a hold on the painting's line.
    @State private var labelOpen = false
    /// Counts each return from the painting alone. The clock coming back
    /// moves the safe area, and at the largest text the memories line kept
    /// a stale frame for VoiceOver; the legend is drawn afresh once the
    /// screen has settled, so every control is where it says it is.
    @State private var returns = 0

    private var hasArt: Bool { feed.image != nil }

    /// Graphite or bone for the time gone, saffron for now and nothing
    /// else, gilt for a day that holds a memory.
    private var palette: DotPalette {
        DotPalette(
            elapsed: Theme.ink,
            today: Theme.saffron,
            remaining: Theme.ink.opacity(hasArt ? 0.24 : 0.15),
            memory: Theme.gilt
        )
    }

    /// How much of the ground lies over the painting so the dots and the
    /// words read on any work: bone by day, lamp black at night.
    private var veil: Double { scheme == .dark ? 0.66 : 0.56 }

    private var scale: TimeScale { TimeScale(rawValue: scaleRaw) ?? .days }

    /// The year picker only makes sense where a dot stands for a slice of
    /// the year. An hour or a minute already names its own day, and shifting
    /// that day's year without a way to also pick the day would just show
    /// the wrong hour under the right label.
    private var supportsYearPicker: Bool {
        scale == .months || scale == .weeks || scale == .days
    }

    private var currentYear: Int { Calendar.current.component(.year, from: Date()) }

    /// The earliest year, before this one, that holds a memory. Nil hides
    /// the picker: a grid with nothing gold in it answers no question.
    private var earliestPastYear: Int? {
        let calendar = Calendar.current
        return memoryStore.memories
            .map { calendar.component(.year, from: $0.date) }
            .filter { $0 < currentYear }
            .min()
    }

    /// The instant the grid is drawn at. A past year is finished, so it is
    /// read from its own last second: every dot filled, every dot openable.
    private func referenceDate(for date: Date) -> Date {
        let calendar = Calendar.current
        guard yearOffset != 0,
              let shifted = calendar.date(byAdding: .year, value: yearOffset, to: date),
              let year = calendar.dateInterval(of: .year, for: shifted) else { return date }
        return year.end.addingTimeInterval(-1)
    }

    var body: some View {
        Wall(feed: feed, alone: $alone, veil: veil, foot: 0.6) { save in
            face(save: save)
        }
        .tint(Theme.gilt)
        .sheet(isPresented: $composing) {
            MemoryComposerView(
                prompt: "What is worth remembering right now?",
                contextLine: "Pinned to this moment. If you also use Randhawa, memories made there carry their place.",
                onSave: { text, photoData in
                    let memory = memoryStore.add(text: text, photoData: photoData)
                    // Saving used to leave you back at the grid with nothing
                    // to point at: the only way back to it was a menu that
                    // stayed hidden until a memory already existed. Open the
                    // memory the moment it is written.
                    justSaved = memory
                    if let photoData {
                        Task {
                            let tags = await MemoryStore.classify(photoData)
                            MemoryStore.shared.setTags(tags, for: memory.id)
                        }
                    }
                }
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingMemories) {
            MemoryListSheet(
                store: memoryStore,
                onThisDayIDs: memoryStore.memories.onThisDayIDs()
            )
        }
        .sheet(item: $opened) { dot in
            DotDetailSheet(dot: dot, store: memoryStore, moments: moments)
        }
        .sheet(item: $justSaved) { memory in
            NavigationStack {
                MemoryDetailView(memory: memory, photoURL: memoryStore.photoURL(for: memory))
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { justSaved = nil }
                        }
                    }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingMailComposer) {
            MailComposerSheet()
        }
        .onAppear {
            CloudSync.startIfEnabled()
            CloudSync.shared?.fetchNow()
            moments = MomentPersistence.load()
        }
        // The day's art: a new day hangs its own work, and the lists are
        // read at most once a day. Out of reach, the kept copy stays.
        .task { await feed.wake() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                memoryStore.reloadFromDisk()
                CloudSync.shared?.fetchNow()
                moments = MomentPersistence.load()
                Task { await feed.wake() }
            }
        }
        // Randhawa's trail, or a fetch from iCloud, can add dots while Bhullar
        // is on screen. Pick them up when it does.
        .onReceive(NotificationCenter.default.publisher(for: MomentSync.didChangeExternally)) { _ in
            moments = MomentPersistence.load()
        }
    }

    /// Everything that stands on the painting: the grid, the legend at its
    /// foot, the two corner controls, and the museum's card when held.
    private func face(save: @escaping () -> Void) -> some View {
        // Ticks at every minute boundary while visible and catches up on
        // foregrounding, so the grid is always current at every scale; the
        // minute grid visibly fills as you watch.
        TimelineView(.everyMinute) { timeline in
            let effectiveDate = supportsYearPicker ? referenceDate(for: timeline.date) : timeline.date
            let position = scale.position(date: effectiveDate)
            let onThisDayCount = memoryStore.memories.onThisDayIDs(now: timeline.date).count

            VStack(spacing: 28) {
                DotGrid(
                    position: position,
                    palette: palette,
                    highlighted: memoryHighlights(at: effectiveDate),
                    selected: opened?.unit,
                    onSelectUnit: { unit in
                        opened = OpenedDot(unit: unit, scale: scale, reference: effectiveDate)
                    },
                    unitName: scale.unitName,
                    marksCurrent: !supportsYearPicker || yearOffset == 0
                )
                .accessibilityIdentifier("grid")
                .id("\(scaleRaw)-\(yearOffset)")
                .transition(.opacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 6) {
                    Text("\(position.percent)%")
                        .font(.system(size: percentSize, weight: .regular, design: .serif))
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    // One line while it fits; at the accessibility sizes the
                    // count and what is left stack instead of truncating.
                    Group {
                        if typeSize.isAccessibilitySize {
                            VStack(spacing: 2) {
                                Text("\(scale.unitName) \(position.index) of \(position.total)")
                                Text("\(position.remaining) left")
                            }
                        } else {
                            Text("\(scale.unitName) \(position.index) of \(position.total) · \(position.remaining) left")
                        }
                    }
                    .font(Theme.label(.subheadline))
                    .tracking(1)
                    .foregroundStyle(Theme.ink.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .accessibilityElement(children: .combine)
                    if supportsYearPicker, let earliestPastYear {
                        HStack(spacing: 20) {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { yearOffset -= 1 }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Previous year")
                            .disabled(currentYear + yearOffset <= earliestPastYear)

                            Text(String(currentYear + yearOffset))
                                .font(Theme.serif(.caption).monospacedDigit())

                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { yearOffset += 1 }
                            } label: {
                                Image(systemName: "chevron.right")
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Next year")
                            .disabled(yearOffset >= 0)
                        }
                        .foregroundStyle(Theme.ink.opacity(0.78))
                        .buttonStyle(.plain)
                        .padding(.vertical, -12)
                    }
                    if !memoryStore.memories.isEmpty {
                        Button {
                            showingMemories = true
                        } label: {
                            Text(memoriesLabel(onThisDay: onThisDayCount))
                                .font(Theme.label(.caption))
                                .tracking(0.8)
                                .foregroundStyle(onThisDayCount > 0 ? Theme.gilt : Theme.ink.opacity(0.6))
                                // A finger's worth of target, without
                                // pushing the lines around it apart.
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, -12)
                        .accessibilityIdentifier("memories")
                    }
                    paintingLine
                    Text("swipe to change scale · tap a dot to open it")
                        .font(Theme.serif(.caption2, italic: true))
                        .foregroundStyle(Theme.ink.opacity(0.55))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        // Clear of the plus in the corner, however many
                        // lines the hint wraps to.
                        .padding(.horizontal, 30)
                }
                .id(returns)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 28)
        // Extra clearance up top, not just 28: the envelope button in the
        // topTrailing overlay below reaches about 58pt in from the corner,
        // and at the finer scales (hours, minutes) the grid tiles edge to
        // edge with no natural gutter, so a plain 28 let it draw right under
        // the button.
        .padding(.top, 64)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(labelOpen ? 0.35 : 1)
        .contentShape(Rectangle())
        // Swiping is the zoom now, which leaves the tap free to mean "open
        // this one". A horizontal drag only, so a downward flick still belongs
        // to whatever sheet is on screen.
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    let target = value.translation.width < 0 ? scale.next : scale.previous
                    Haptic.tick()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        scaleRaw = target.rawValue
                    }
                }
        )
        // A pinch outward leaves the painting alone, as a tap on its line does.
        .simultaneousGesture(
            MagnifyGesture()
                .onChanged { pinch in
                    if pinch.magnification > 1.12, hasArt, !alone, !labelOpen {
                        withAnimation(.smooth) { alone = true }
                    }
                }
        )
        .overlay(alignment: .bottomTrailing) {
            Button {
                composing = true
            } label: {
                CornerGlyph(systemName: "plus")
            }
            .accessibilityLabel("Remember")
            .accessibilityShowsLargeContentViewer()
            .accessibilityIdentifier("remember")
            .padding(17)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                writeToMakers()
            } label: {
                CornerGlyph(systemName: "envelope")
            }
            .accessibilityLabel("Write to the makers")
            .accessibilityShowsLargeContentViewer()
            .accessibilityIdentifier("write")
            .padding(17)
        }
        .overlay(alignment: .bottom) {
            if labelOpen, let work = feed.work {
                ZStack(alignment: .bottom) {
                    // A tap anywhere off the card folds it.
                    Color.clear
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .onTapGesture { foldLabel() }
                        .accessibilityHidden(true)
                    LabelPlaque(
                        work: work,
                        liked: feed.liked(work),
                        like: { Haptic.tick(); feed.like(work) },
                        save: { foldLabel(); save() },
                        close: { foldLabel() }
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    .transition(.scale(scale: 0.9, anchor: .bottom).combined(with: .opacity))
                    .accessibilityAction(.escape) { foldLabel() }
                }
            }
        }
        .onChange(of: labelOpen) { _, open in if open { Haptic.soft() } }
        .onChange(of: alone) { _, now in
            guard !now else { return }
            Task {
                try? await Task.sleep(for: .seconds(0.7))
                returns += 1
            }
        }
        // The card follows the work: when the wall goes bare, it folds.
        .onChange(of: hasArt) { _, has in if !has { labelOpen = false } }
    }

    private func foldLabel() {
        withAnimation(.snappy) { labelOpen = false }
    }

    /// The painting's label in one quiet line: its title in short, who made
    /// it and when, cut on a whole phrase. A tap leaves the painting alone;
    /// a hold raises the museum's card.
    @ViewBuilder private var paintingLine: some View {
        if hasArt, let work = feed.work {
            ViewThatFits(in: .horizontal) {
                paintingText(work.brief).fixedSize()
                paintingText(work.shortTitle).fixedSize()
                paintingText(work.shortTitle).fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            // It grows with the words as far as the first accessibility
            // size, so the grid above keeps its room.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            // A finger's worth of target, and clear of the plus.
            .padding(.vertical, 12)
            .padding(.horizontal, 30)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.35, maximumDistance: 24) {
                withAnimation(.snappy) { labelOpen = true }
            }
            .onTapGesture {
                withAnimation(.smooth) { alone = true }
            }
            .padding(.vertical, -8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Today's painting: " + work.brief.replacingOccurrences(of: "  \u{00B7}  ", with: ", "))
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Shows the painting alone")
            .accessibilityAction { withAnimation(.smooth) { alone = true } }
            .accessibilityAction(named: "The museum's label") { withAnimation(.snappy) { labelOpen = true } }
            .accessibilityIdentifier("painting")
        }
    }

    private func paintingText(_ words: String) -> some View {
        Text(words)
            .font(Theme.serif(.caption, italic: true))
            .foregroundStyle(Theme.ink.opacity(0.72))
    }

    /// The units of the visible scale that hold at least one memory: same
    /// year for the year scales, same day for the day scales.
    ///
    /// Only memories light a dot, never moments. Somewhere you merely were is
    /// not the same as something you chose to keep, and a grid that glowed for
    /// every day you left the house would say nothing at all.
    private func memoryHighlights(at date: Date) -> Set<Int> {
        let calendar = Calendar.current
        var indices: Set<Int> = []
        for memory in memoryStore.memories {
            switch scale {
            case .months, .weeks, .days:
                guard calendar.isDate(memory.date, equalTo: date, toGranularity: .year) else { continue }
            case .hours, .minutes:
                guard calendar.isDate(memory.date, inSameDayAs: date) else { continue }
            }
            indices.insert(scale.position(date: memory.date, calendar: calendar).index)
        }
        return indices
    }

    private func memoriesLabel(onThisDay: Int) -> String {
        if onThisDay > 0 {
            return onThisDay == 1 ? "1 memory on this day" : "\(onThisDay) memories on this day"
        }
        let total = memoryStore.memories.count
        return total == 1 ? "1 memory" : "\(total) memories"
    }

    private func writeToMakers() {
        if MFMailComposeViewController.canSendMail() {
            showingMailComposer = true
        } else if let url = URL(string: "mailto:\(LoopMail.address)") {
            openURL(url)
        }
    }
}

/// A corner control: a 38 point plaque, round, with its gilt hairline,
/// inside a 44 point target. The glyph
/// stops growing at the largest standard size so it never outgrows its
/// circle; at the accessibility sizes a long press shows it large instead.
private struct CornerGlyph: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.body.weight(.medium))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(Theme.ink)
            .frame(width: 38, height: 38)
            .background(Theme.plaque.opacity(0.92), in: Circle())
            .overlay(Circle().strokeBorder(Theme.gilt.opacity(0.55), lineWidth: 0.5))
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
    }
}

/// The dot the user tapped, and everything needed to say what it covers.
struct OpenedDot: Identifiable {
    let unit: Int
    let scale: TimeScale
    /// A date inside the span the grid is currently showing, which fixes which
    /// year (or which day) unit number `unit` belongs to.
    let reference: Date

    var id: String { "\(scale.rawValue)-\(unit)" }

    var interval: DateInterval? {
        scale.interval(ofUnit: unit, containing: reference)
    }

    var title: String {
        scale.label(ofUnit: unit, containing: reference)
    }

    /// Whether this dot is still ahead of the reference date.
    var isFuture: Bool {
        guard let interval else { return false }
        return interval.start > reference
    }
}

/// One stay in one place: consecutive moments close enough together to be the
/// same spot, kept as a span rather than a cluster so returning somewhere later
/// in the day reads as a second visit, in order, the way it happened.
private struct Visit: Identifiable {
    let id = UUID()
    var latitude: Double
    var longitude: Double
    var start: Date
    var end: Date
    var count: Int

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// Groups moments into visits by walking them in time order. A moment joins the
/// current visit while it stays within `radiusMeters` of that visit's running
/// centre, and starts a new one when it does not.
private func visits(in moments: [Moment], radiusMeters: Double = 150) -> [Visit] {
    var result: [Visit] = []
    for moment in moments {
        if var current = result.last,
           MomentGeometry.metersBetween(current.latitude, current.longitude, moment.latitude, moment.longitude) <= radiusMeters {
            let n = Double(current.count)
            current.latitude = (current.latitude * n + moment.latitude) / (n + 1)
            current.longitude = (current.longitude * n + moment.longitude) / (n + 1)
            current.end = Swift.max(current.end, moment.date)
            current.count += 1
            result[result.count - 1] = current
        } else {
            result.append(
                Visit(
                    latitude: moment.latitude,
                    longitude: moment.longitude,
                    start: moment.date,
                    end: moment.date,
                    count: 1
                )
            )
        }
    }
    return result
}

/// What one dot held: where you were, and what you kept, on a plaque over
/// that day's painting. This is the whole point of the pairing. Randhawa
/// gathers the places; Bhullar is where they come back, filed under the hour
/// they happened.
private struct DotDetailSheet: View {
    let dot: OpenedDot
    @ObservedObject var store: MemoryStore
    /// Handed in already loaded, so tapping a dot never touches the disk.
    let moments: [Moment]
    @ObservedObject private var placeNames = PlaceNames.shared
    @ObservedObject private var feed = Feed.shared
    @Environment(\.dismiss) private var dismiss

    @State private var stays: [Visit] = []
    @State private var memories: [Memory] = []
    /// The day's own work, when the phone holds its picture. A day still
    /// ahead keeps its painting for the day itself.
    @State private var work: Work?
    @State private var picture: UIImage?
    /// A slice of the year that has its painting opens tall, the work seen
    /// above the plaque; an hour or a minute opens at half, as it did.
    @State private var detent: PresentationDetent

    init(dot: OpenedDot, store: MemoryStore, moments: [Moment]) {
        self.dot = dot
        self.store = store
        self.moments = moments
        var tall = false
        if !dot.isFuture, dot.scale != .hours, dot.scale != .minutes, let start = dot.interval?.start {
            tall = Feed.shared.lead(on: start) != nil
        }
        _detent = State(initialValue: tall ? .large : .medium)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { frame in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        head
                        if dot.isFuture {
                            empty("Not yet.", "This one has not happened.")
                        } else if stays.isEmpty && memories.isEmpty {
                            empty("Nothing kept.", emptyDetail)
                        } else {
                            if !stays.isEmpty {
                                section("Where you were")
                                ForEach(stays) { stay in
                                    row(for: stay)
                                }
                            }
                            if !memories.isEmpty {
                                section("What you kept")
                                ForEach(memories) { memory in
                                    NavigationLink {
                                        MemoryDetailView(memory: memory, photoURL: store.photoURL(for: memory))
                                    } label: {
                                        MemoryRow(memory: memory, photoURL: store.photoURL(for: memory))
                                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        if let work, picture != nil {
                            section("The day's painting")
                            LabelLines(work: work)
                                .padding(.top, 8)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .plaque()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                    // The plaque stands at the foot, the painting seen above
                    // it; a long day scrolls.
                    .frame(maxWidth: .infinity, minHeight: frame.size.height, alignment: .bottom)
                }
            }
            .background { PaintedGround(image: picture, whole: false) }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Theme.gilt)
        .presentationDetents([.medium, .large], selection: $detent)
        .presentationBackground(Theme.ground)
        .onAppear(perform: load)
        .task(id: feed.kept) { await hang() }
    }

    /// The plaque's head: which unit this is in small gilt capitals, the
    /// way out beside it, and the day's own name in the serif.
    private var head: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(dot.scale.unitName) \(dot.unit)")
                    .font(Theme.label(.caption))
                    .tracking(1)
                    .foregroundStyle(Theme.gilt)
                Spacer(minLength: 12)
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .font(Theme.label(.footnote))
                        .tracking(1)
                        .foregroundStyle(Theme.gilt)
                        .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.vertical, -12)
            }
            Text(dot.title)
                .font(Theme.serif(.title3))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private func section(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Hairline(strength: 0.4)
            Text(name)
                .font(Theme.label(.caption))
                .tracking(1)
                .foregroundStyle(Theme.gilt)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 14)
        .padding(.bottom, 2)
    }

    private func row(for stay: Visit) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(placeNames.name(for: stay.coordinate) ?? "Locating…")
                .font(Theme.serif(.body))
                .foregroundStyle(Theme.ink)
            Text(timeSpan(of: stay))
                .font(Theme.serif(.caption))
                .foregroundStyle(Theme.ink.opacity(0.7))
                .monospacedDigit()
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .onAppear { placeNames.resolve(stay.coordinate) }
    }

    private func timeSpan(of stay: Visit) -> String {
        let start = stay.start.formatted(date: .omitted, time: .shortened)
        // A single dot is an instant, not a stay, and saying "9:12 to 9:12"
        // would be a small lie about how much we know.
        guard stay.end.timeIntervalSince(stay.start) >= 60 else { return start }
        return start + " to " + stay.end.formatted(date: .omitted, time: .shortened)
    }

    private var emptyDetail: String {
        TrailSettings.cadence.isOn
            ? "No places and no memories from this stretch of time."
            : "No memories from this stretch of time. Randhawa, the sibling map app, can fill these in with the places you went."
    }

    private func empty(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Theme.serif(.headline, italic: true))
                .foregroundStyle(Theme.ink)
            Text(detail)
                .font(Theme.serif(.subheadline))
                .foregroundStyle(Theme.ink.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func load() {
        guard let interval = dot.interval else { return }
        stays = visits(in: moments.within(interval))
        memories = store.memories.within(interval)
    }

    /// The painting of the day this dot begins on, from the kept copy only.
    /// Nothing is asked of the network for a day opened.
    private func hang() async {
        guard !dot.isFuture, let start = dot.interval?.start, let lead = feed.lead(on: start) else { return }
        guard let found = await feed.picture(of: lead) else { return }
        work = lead
        picture = found
    }
}

#Preview {
    ContentView()
}

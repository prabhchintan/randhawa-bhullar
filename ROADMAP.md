# Roadmap

One repository, three apps, four lanes (the third app is private, see the end). Randhawa is space, Bhullar is time,
and MemoryKit is the substrate both of them read: the shared files, the
shared iCloud schema, the idea of a memory. The apps are free to drift apart
in look, feature, and pace. The substrate is not free to fork. (Why one
repository? See the note at the end.)

Work is tracked as GitHub issues labeled `randhawa`, `bhullar`, and
`memorykit`, with milestones per app release. This file is the readable
summary; the issues are the working truth. The names, the story behind
them, and the rule that keeps that story quiet live in
[VISION.md](VISION.md).

## MemoryKit, the substrate

- Shipped: first release. Memories (a thought, a photo, a place, a time),
  App Group storage, optional sync through the user's private CloudKit
  database. 3.1 added `source` to a moment (local only, absent from the
  CloudKit schema). 3.2 added the shared place-name cache, the export file,
  and camera capture in the composer.
- The rule that outranks every item below: any change to the stored formats
  must remain readable by the previous shipped version of both apps, because
  users update the two apps at different times. The contract is documented
  in [MemoryKit/README.md](MemoryKit/README.md).

## Randhawa, space

- Shipped: 3.0, memories on the map, optional iCloud sync, the Map widget as
  the one widget. 3.1, the trail as an opt-in. 3.2, the ink: the trail as the
  default way the map is made (see "The one we reversed, twice" below), the
  map redrawn as blots and threads with today in orange, the veil between map
  and constellation, blots and memories you can open, a place sheet that is
  the natural door to writing a memory, export of everything, and a widget
  drawn with the same ink.
- Next: whatever the loop learns (see [LOOP.md](LOOP.md)).
- Considering: iPad layouts that actually use the width; a quiet way to show
  the year's shape over time.
- Resolved: clustering was O(moments x clumps) on the main thread; 3.1 gave
  it a grid index and 3.2 moved all drawing into a per-tile overlay renderer
  from data prepared once per change, so a year of trail dots costs what a
  week of opens used to.

## Bhullar, time

- Shipped: 2.0, memories in the grid, gold days, "on this day". 2.1, swipe
  to change scale and dots you can open, with place names from Apple's
  geocoder. 2.2, gold memory days in the widgets, the camera in the composer,
  and the shared place-name cache. 2.7, the largest text and VoiceOver,
  gold in the scale widget, and past years in the grid.
- Shipped 2026-12-27, Bhullar 2.8 (13): the year turn. A past year draws
  whole, with every dot openable, instead of stopping at today's date; a week
  dot opens its own week where weeks follow ISO, and a year of 52 weeks shows
  52; a week across New Year names the right year. Checked by
  `scripts/yearturn.swift`.
- Next: whatever the loop learns. First, seen on the walk of 2026-12-30: at
  the largest text the minutes line still truncates ("Minute 1,283 o...").
  It waits for the quiet tempo to lift, and for the redraw if that comes
  first.
- Considering: a year picker to look at past years' grids; the minutes scale
  on Apple Watch someday.

## chintan, the door (private)

- Since 2026-09-21, the maintainer's word: a third app, `Chintan/`, his own
  door to chintan, the butler on his home machine. An audience of one,
  through TestFlight internal testing, never the store. The brief is
  [Chintan/BRIEF.md](Chintan/BRIEF.md); the covenant is LOOP.md's section
  "chintan, the private app". First build: a conversation with chintan and
  the house's one-screen view, nothing more. Scaffolded 2026-09-22: two
  tabs (the study, the jharokha) and settings with the house address and a
  health check, building for the simulator. Bundle id
  `Prabhchintan.Chintan` is registered; the app record itself needed the
  maintainer, App Store Connect has no API for creating one (confirmed
  2026-09-22: `POST /apps` answers 403, "does not allow CREATE"). Done
  2026-09-22: the maintainer made the record by hand (name Prab on Apple's
  ledger, display name chintan on the phone) and this run archived,
  uploaded 1.0 (1), and created the internal TestFlight group "house" with
  the maintainer as its one tester, set to receive builds automatically
  (`scripts/asc.py testflight`, idempotent for future uploads). Since
  2026-09-22 noon the app has a second lane (BRIEF.md, "The second lane"):
  chintan writes Swift from the house and `.github/workflows/chintan.yml`
  does only the Mac part, nightly on yantar once `scripts/yantar-runner.sh`
  has run there. The board tab is the first rung; marking done,
  notifications and a widget follow on the maintainer's word.

## The loop's backlog

The loop (LOOP.md) chips through this list on its own, one small piece per
run, in this order unless a message from the maintainer says otherwise. Each
item is written so a session can tell when it is done.

1. **Watch the ink on real data.** Tune blot alpha, thread alpha and the
   thread gap against the maintainer's own map at street and city scale
   until threads read as movement, not as a web. Done when two consecutive
   weekly summaries have nothing to change. Shipped constants unchanged
   since 3.2: two consecutive readable weeks (2026-09-06, 2026-09-13) both
   read as movement (136 of 139, then 96 of 98 consecutive pairs more than
   150m apart) with no anomaly asking for a tune. Done, 2026-09-13.
2. **A note to the loop, from inside the apps.** Today a memory that begins
   with `@loop` is filed as a note to the loop by `scripts/mymap.py`, which
   costs no app change but leaves the note on the map as a memory. The
   proper version: a quiet "Write to the makers" entry in each app's menu
   that opens the system mail sheet, prefilled to
   loop@pulse.prabhchintan.com, so the app itself still sends nothing and
   "no servers of ours" stays literally true. Anyone can use it (the public
   half of the loop); the maintainer's own address is what the loop treats
   as its private inbox. Copy stays quiet, one menu line. Done when it ships
   in both apps and the maintainer's first note through it arrives. Shipped
   2026-08-19 (Randhawa 3.3, Bhullar 2.3); his first note arrived 2026-08-21.
   Done.
3. **One voice for the mail.** The site's Pulse worker already writes to the
   maintainer about visitors; the loop now writes from the same worker in a
   different voice. Give them one template, one sender family and one
   cadence so the inbox reads as one system, and let the loop's summary
   carry the site's numbers on Sundays if that proves useful. Not before 1
   and 2. Passed, 2026-09-16 (chintan): since 2026-08-30 both feeds land
   with chintan first, who reads them against the raw data and passes the
   maintainer only what earns his attention, once, in one voice; the human
   half of this item is solved outside the apps, and a Sunday summary
   carrying the site's numbers would only duplicate what chintan already
   reads, for no gain. If anything of it is worth keeping it is a stable
   subject and shape for the Sunday report so it parses without guessing,
   a tidy-up in passing rather than a backlog item.
4. **"On this day" on the map**, not only in the list (from the Randhawa
   lane below). Shipped 2026-08-26: a memory made on this calendar date in
   an earlier year now wears an orange halo in the shared ink, on the map
   and in the widget, the same set the list already sections off. Done.
5. **Gold in Bhullar's Lock Screen accessories** and the year picker, from
   the Bhullar lane, when nothing above is open. Next, chosen 2026-09-13
   (chintan): the first thing in a while a person carrying the app would
   actually notice. First piece done 2026-09-16: BhullarDayWidget and
   BhullarYearWidget have lit gold memory days on every family, Lock Screen
   accessories included, since 2.2; BhullarScaleWidget, the configurable
   "Dots at Any Scale" widget offering the same families, never did,
   because its timeline entries never computed which units held a memory.
   Fixed: its provider now calls the same highlighting helper as the two
   fixed widgets, for every entry. Second piece done 2026-09-20: the month,
   week and day scales in Bhullar's main view can now step back to any past
   year that holds a memory, one year at a time, bounded above at the
   current year and below at the earliest year with a memory (the picker
   stays hidden until a second year exists to look at). Both pieces are
   built and on main. Not shipped: chintan asked (2026-09-16, 2026-09-19)
   that the two halves go out together as one release candidate, which
   waits on the shipping gate in LOOP.md, not on more code. Shipped
   2026-10-14 as Bhullar 2.7 (12), with FUNNEL cut 2, on chintan's word. Done.
6. **Xcode 27 before April 2027.** From April 2027 App Store Connect takes
   uploads only when built with the iOS 27 SDK (ITMS-90725, chintan,
   2026-11-21). On 2026-11-22 yantar and the loop's runner (`macos-15`,
   newest Xcode 26.3) both had Xcode 26.3. Done when yantar runs Xcode 27,
   `loop.yml` and `build.yml` sit on a runner image that carries it, and
   one clean simulator build of each app has passed on each, well before
   April 2027. 2026-11-25: GitHub's `xcode-27` image label (macOS 27, still
   a preview) carries it; `macos-26` stops at Xcode 26.6. The loop's token
   cannot push workflow files (no `workflows` permission), so the first
   step, a second job in `build.yml` on `runs-on: xcode-27` with
   `continue-on-error: true` running the same two builds, waits for a push
   from a machine that can.

## Both, eventually

- Say "open source" inside the apps and on the App Store pages, linking back
  to this repository
- Localization, starting with Punjabi
- A shared timeline view: every memory, place and time together (the closest
  the two apps will ever come to being one)

## Will not happen

- Accounts, passwords, or any sign-in of our own; the Apple Account is the
  account
- Analytics, tracking, or ads. Apple's own opt-in App Store analytics and
  the maintainer's own map are the only signals the project reads (see
  [LOOP.md](LOOP.md)); nothing in the apps phones home.
- Servers of ours; sync lives in the user's private iCloud, which we cannot
  read
- Location read without the user's explicit permission, in any release

## The one we reversed

Through 3.0 this file said, flatly, that background location would never
happen: location was read once per open, while the app was open, and never
otherwise. 3.1 breaks that. The reversal is written down here rather than
quietly deleted, because a promise that disappears from a document is worth
less than one that is argued with.

The case against it was that a map you have to earn by opening the app is a
better object than a map that happens to you, and that the surest way never
to leak a location is never to read one. Both are still true. What changed is
that the second app makes the first argument weaker: once a dot in Bhullar can
be opened, the question it answers is "where was I during this hour", and a
map made only of app openings answers that only for the hours you happened to
reach for your phone. The gaps were not restraint, they were just gaps.

So the promise became narrower, and the narrower version is the one that
carries the weight. As 3.1 wrote it, the first line read "off by default, and
off after every update"; the second reversal, below, rewrote that line and
only that line:

- It asks before it listens. First launch says in plain words what the map
  will do, then iOS asks in its own words, and iOS asks a second time before
  background access becomes permanent. Nothing is monitored until the user
  has said yes, and one screen (or Location in Settings) turns it off, at
  once.
- No continuous location, ever. Only significant-change and visit monitoring,
  the two low-power APIs. No location background mode, so the app cannot ask
  the system to keep it running.
- The cadence is a ceiling, not a schedule. Nothing polls, nothing wakes on a
  timer, and standing still produces nothing.
- Whatever it gathers can be taken back. "Forget the trail" deletes every dot
  the trail placed, on the device and in iCloud, and leaves the ones the user
  placed by hand.
- It still goes nowhere. Same file, same private CloudKit database, same
  absence of servers of ours.

If a future release cannot honour all five, it should turn the trail off
rather than weaken the list.

## The one we reversed, twice

3.1 shipped the trail off by default. 3.2 (2026-08-16) makes it the default:
a new install asks for location once, from the intro, and if the answer is
yes the map starts drawing itself. Someone who granted While Using before
3.2 is shown one card and asked. The reason is the same one that argued for
the trail in the first place, followed to its end. A map made of app opens is
a worse object than a map made of days; the argument for the trail was that
the gaps were not restraint, only gaps. Once that is believed, keeping the
better map behind a menu nobody opens is not caution, it is a worse product
with a clear conscience. The consent is unchanged in kind: the same iOS
prompt, the same second prompt from iOS later, the same one screen to stop.
What changed is that the app now says up front what it is for, and stops
pretending its opening gesture is the whole of it.

The list above still holds, and "off by default" was replaced rather than
deleted so that this document keeps the shape of what was promised when.

## Why one repository

Newton kept space and time separate. Minkowski fused them. The current
picture pulls them apart again, but asymmetrically: space is structure, and
time is the process that updates the structure. Two kinds of thing, one
substrate. That is exactly the shape of this codebase: two apps with their
own identities, one substrate they both read live on the same device. Repos
that share a mutable data contract belong together, because the worst bug
these apps could ever ship is the two of them disagreeing about what a
memory is.

The split criteria, written down so this stays a decision and not inertia:
extract MemoryKit as a versioned Swift Package when it goes quiet for
several releases while the apps keep moving; split the app repos only if
either app grows a life of its own (separate maintainers, separate
community). Git can split a directory out with its full history in an
afternoon, so nothing is lost by waiting until the need is real.

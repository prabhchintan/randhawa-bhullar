# chintan, the private app: the sprints

The maintainer's word, 2026-09-22, 17:59, on the study line: the first build
is "very raw and unusable as a human", so run "hyper agile sprints assessing
the app from all angles, product, design and code", and "make it the HQ as
an iOS app where I can visually see the system we have built come to life".
Pace it by the usage meters, leaving room for his own conversations, the
rounds and darban. This file is the sprint's memory: the vision, the rules,
the backlog, the ledger. One read before every sprint, one ledger line after.

## The vision

THE SHELL, 2026-12-25 (his word on a sketch, after a review of eight weeks
of his own use; this governs, and everything below it in this section is
history). One page and two things that open from it.

- Home: the day's painting, full bleed and untouched, and one legend at its
  foot: the date and whose line it is, the line whole (up to four lines,
  ending on a whole word, never three dots; tapped, it opens on its plaque
  with his marks), a hairline, then up to three rows of words a thumb tall
  (LETTER, VISITORS, TODAY, each absent when it has nothing true to say),
  and the painting's label in one line, the museum's card, keep and
  Settings on a hold of it. No bar, no chips, no rings, no dot, no "next".
  The painting alone is one tap on the bare picture or a pinch (his word
  Fri 2026-12-25 11:22, after a morning of the double tap: the full screen
  as it was); there a tap brings Home back, a second tap likes, a hold
  keeps, a swipe turns either way and round; a hold on the picture at Home
  raises the card with keep, more and less. Every touch answers with a
  haptic asked outright (Haptic, Home.swift). Type set small. The widget
  lands on Home.
- The letter: the same paper, face and masthead, full screen from its row.
  It returns to where he stopped in each issue; a talk, a thread, a lesson
  and a teacher get room, picks sit tight; a picture keeps its true shape
  and a white ground gets a mat at night; More and Keep are plain words a
  thumb tall, Less and a word of his own wait behind a hold; it ends on a
  colophon with the way to the issue before. Seven issues stay on the phone.
- Visitors: a sheet from its row, the headline sentence, the people who
  read most first, one face per row, and a person's visits on the same glass.

The rules that came with it. Home is one call (GET /v1/home, kept on the
phone, drawn from the kept copy on frame one; a house without it is read by
its older doors). Out of reach there is no spinner and no word about the
wire: the kept copy stays and says its day once that day has passed.
Nothing he would miss lives in Caches. A tap leaves the phone only when the
house says 200, and says which device and build sent it. The plates are
taken against a stand-in house of frozen, invented bodies (scripts/see.sh,
scripts/standin.py, scripts/fixtures), never the real one. Gone: the study,
the Mirror and Board pages, Your word, the feed, the house's word, the
rings. The Mac wall keeps its own root (MacWall.swift) and its board
column. The walk (walk.sh and ChintanWalk, `see.sh --walk`) takes this
shell end to end against the same stand-in and says PASS or FAIL for each
thing it checked; `see.sh --evidence`, `--resume` and `--hitches` are gone,
and so is the hitch meter. The widget's look (widget.sh) asks the stand-in
too. Settings stands on the letter's paper, not on the painting.

RE-CUT 2026-11-20 (his word, the study line; the ledger's entry of that day):
three pages, Home, Board, Mirror. The study (the chat) is unhung: he did not
use it. Where this section still says study, read it as history.

The house in his pocket. Not a chat wrapper and not a dashboard: a warm,
quiet place that shows the household alive (what the day holds, what the
house is doing, what needs him) and lets him talk to chintan when he wants
to. The values are GHAR.md's: warm not corporate, minimal and native, one
person, gentle pace. A screen should read at a glance, the way a good note
on the kitchen table does; nothing on it explains its own shape; nothing on
it is a chore for him.

The maintainer's word, 2026-09-22 19:23, which now governs the whole look:
"a visual, very highly aesthetic and beautiful and pretty, like European
paintings in a museum pretty, app, that I use to run my life, talk to you
or darban or yaar, look at my to dos but in the same philosophy as our
email, basically a painting ... actual paintings that fit the iPhone frame
... unless there is an action or something in which case it is tastefully
and elegantly placed." So: the app is a painting first. Home is the day's
painting, full bleed, a real public-domain work chosen for the phone's
frame (the house door serves it: `GET /v1/painting` gives title, artist,
year, credit and `image`; `GET /v1/painting.jpg` is the picture, from the
house, so the app still talks to one host), with the day's few lines and
any action placed on or beside it the way a museum places a label: small,
exact, never shouting. His word on the first painting Home (2026-09-22
19:38): "freaking beautiful and exactly what I meant", with one change: the
tab bar underneath is part of the art like the date and the label, the
painting runs under it, never an opaque strip cutting the canvas; that is
the standard every screen is held to from here. The to-dos keep the day
card's philosophy (only
dated things with a consequence, one screen, nothing habitual, done means
gone) and, once the app is good enough, replace the daily mail card
outright; mail that needs his hands and is a positive thing stays mail.
Later rungs, on his word: darban and yaar as voices in the study (each a
door on the house), and Jev-style cheap judgments behind the scenes.

The maintainer's word, 2026-09-23 20:05 (the study line), on the app as it
stands: "Art work is an absolute home run"; the day's line ("quiet evening")
"absolute chef's kiss"; "board study and visitors are amazing"; "incredible
stuff on this app". Weights (BUTLER 31): the painting-first Home, the one
line for the day, and the three rooms are the behaviours to keep. And his
ideas, which set chunks I to L below: Home "should only worry about today"
and be "the most calming place to be", an overview of the day and the date
and a line that changes with what is going on and where he is (the house
now learns home and work from the phone's fixes, POST /v1/location, and the
line says "quiet evening at home"); the titles of the actions "as minimally
descriptive as they can be while carrying the highest information density";
the art library "seemingly infinite" (the house: a third museum, Chicago,
and a seen ledger so nothing returns within a year) and every picture
covering the entire screen, never "weirdly re sized or cropped" (the house
now composes each picture for the phone's frame the way his example shows:
cropped to fill from a little above the middle, never letterboxed; the app
shows it edge to edge with its own dimming, no crop of its own);
the usage circles kept but "placed neatly below", the art given the room;
the app icon "classy like the app now"; the Board's week broken by day and
"later for the rest of them combined"; and the app made by the latest
models on the house's latest refinements, biased to high effort unless the
meters are low (the sprint workflow carries `effort`, from the gear).

The shape to grow into (three tabs, in this order; the fourth, the House,
was built in sprint 21 and cut on his word of 2026-09-24 04:46: the rings
on Home already give him the house's pulse, so a tab for it had no point):

1. **Home** (the jharokha, reborn native). One screen: the date and the day
   in a sentence, today's to-dos with their consequence, the next thing on
   the calendar, and the house's pulse as quiet tiles (rounds, hands,
   meters, the doctor's word). Data from `/v1/cockpit` (the house has
   `ghar cockpit --json`; add a `/v1/cockpit.json` door when the tiles
   need structure).
2. **The board.** To-dos grouped Today, This week, Later, each with its
   date and lead; done from the phone (`POST /v1/done {"text": ...}` on
   the house door, which runs `ghar done`); the why on tap.
3. **The study.** The conversation with chintan: readable bubbles, time
   stamps, a thinking state that feels alive, history kept, failures said
   plainly, retry, the composer never lost under the keyboard.

The maintainer's word, 2026-09-22 19:44, on the whole app: every tab works
the way Home works, the painting under everything, the conversation too,
with translucent and opaque layers so the text makes sense; all three
voices in the app (chintan, darban, yaar); and the look re-cut: "colors
could be classier and more elegant, the brown seems kinda low class. I
want this to feel like a high end museum but also incorporate Sikh and
Indian art in it, though extremely classy and tasteful imagery and art.
Architecture, art, you get the idea." And: Opus is said to have amazing
aesthetic standards; show them.

## The look (re-cut 2026-09-22 evening, governs every screen)

A high-end museum, not a paper notebook. Think the wall label, the gilt
hairline, the quiet of a gallery at night. The warm brown paper is retired.

- Ground: the painting. Where there is no painting (never, ideally) the
  ground is bone in light (a cool ivory, not tan) and lamp black in dark (a
  warm near-black, gallery walls after hours). No brown, no beige cards.
- Ink: graphite in light, bone in dark. Never pure black on pure white.
- One accent, used hair-thin: old gold (a muted gilt, the frame's edge),
  for rules, the active tab, a date. Saffron survives as a single mark
  only (the day that has come, a thing that needs his hand); never a fill,
  never a tint over a screen.
- Surfaces for text: glass over the painting (ultra thin material), a soft
  gradient scrim at the foot or head of the picture, or a small opaque
  plaque in bone or lamp black with a gilt hairline for the densest text
  (the conversation). Each tab picks the lightest surface that keeps its
  text legible in both modes; the picture is always seen through or
  around it. Never a full-width opaque strip, never a card grid.
- Type: the serif for titles and the day's line; small capitals with
  tracking for labels and section names, the way a museum letters a wall;
  the body in the text style. Few sizes, large gaps.
- The tab bar is drawn on the art: translucent, the icons in bone, the
  active one in gilt, the painting running under it (his word, 19:38).
- The collection: real works from open collections (The Met, Cleveland),
  chosen for the phone's frame. European painting and the subcontinent's
  own: Pahari, Kangra, Guler, Basohli, Sikh school, Mughal, Deccan, Rajput;
  ragamala, court, landscape, nayika, architecture (Amritsar, the forts,
  the havelis, in period photographs and drawings). Tasteful and exact:
  the house never shows the Gurus under a to-do list or a chat (works
  depicting the Gurus are left out of the daily rotation, his to overrule,
  and explicit bedroom scenes too, asked of the house in sprint 82),
  nothing lurid, nothing kitsch, no clip-art Khanda, no orange gradients.
  The label is the only decoration: title, artist, year, credit, on tap.
- Left out, by name (the Opus 5.5 playbook, 2026-09-23: with no direction the
  model falls back on a few default styles, and a list of named patterns
  works where "avoid a generic look" does not): brown or beige anywhere,
  card grids and drop-shadow cards, pill-shaped buttons, numbered 01 / 02 /
  03 section labels, italic accent words inside headings, monospace labels,
  gradients as decoration, stock grouped-list grey, emoji as icons, badges
  and counters, progress bars where a ring or a bar of ink would do, and
  any strip that cuts the painting edge to edge. When a look shows a new
  default nobody asked for, add it here and re-cut.
- Motion: none for its own sake. A painting fades in; a done thing lifts
  off its leaf; the thinking state breathes.

The older words still hold where they do not conflict: system fonts, real
SF Symbols, every string in the house's voice, dark mode first-class,
visual before verbal (his word, 09-22 19:18): a number is a ring or a bar
before it is a digit, text only where it earns its place, nothing on a
screen explains its own shape.

## The doors the house serves (chintan-app, one host)

`/v1/health`, `/v1/cockpit` (text), `/v1/board` (the to-dos as text),
`/v1/painting` and `/v1/painting.jpg` (the day's painting), `/v1/pulse`
(meters[] with key, name, fraction 0 to 1, resets, words; tended = the last
round's time), `/v1/icon.png?seed=B` (the build's icon, since 09-24),
`/v1/paintings` (the shelf: today's first then the days ahead, each with an id and
its `image` path; `/v1/paintings/ID.jpg` is the picture at the phone's size; the
phone keeps the whole shelf, since 09-23), `/v1/visitors` (the site's visitors as
people, newest last seen first; `/v1/visitors/VID` is one person with `visitList`,
each visit's `steps` as page and seconds; since 09-23), `/v1/say` and `/v1/say/ID` (the conversation; since 09-22 evening `POST
/v1/say {"text": ..., "to": "chintan"|"darban"|"yaar"|"hawa"}` reaches the voice
named, chintan when unnamed, and `GET /v1/voices` lists them with a line
each and their state; hawa since 09-25, the air, its spool in RAM and wiped
when the conversation ends, and the app keeps it nowhere either), `POST /v1/done {"text": ...}` when the board asks for
it, `/v1/titles` (since 09-25 08:50: the house's own short name for every open
thing, {"titles": [{"line", "title", "hour"}]}, a model names each line once,
one to four words, the hour a clock time or a word like "evening"), `/v1/wall/next?frame=large|medium|small` (since
09-28, the widget's: one fresh work off the walls' loop, `image` its cut for that frame),
`/v1/feed` and `/v1/feed/kept` (since 10-11, the feed: rows with id, ts, source,
kind, title, url, text, score, status, image; `POST /v1/feed/ID {"status"}` and
`POST /v1/feed/ID/like`; `image` an https address, a page's own picture or a
museum's for kind "art", the one thing the app fetches from elsewhere, since
sprint 65), `/v1/mail` (the Mac wall's Imbox, {"mail": [{id, who, subject, at}],
"count"}, answering by sprint 79), `/v1/look` (wanted, chunk P: the look as
tokens, its shape under P; the app reads it since sprint 80 and draws the
shipped look while the house answers 404), `/v1/feed/away` (since sprint 68: {"url", "mark", "token"}, the
worker's two https doors and the phone's own key, asked once a run when the
house answers and kept in the Keychain; while the house is away the feed reads
`url` and posts marks to `mark` with the key as a bearer, BRIEF.md's second
exception). Anything shown as a number, ring or bar comes from one of these or is
not shown.

## The rules of a sprint

- One improvement per run, finished: designed, built, seen in the
  simulator screenshots, and written into the ledger. Small and whole beats
  large and half.
- Product before polish: the order of the backlog is the order of value to
  a person holding the phone. Skip ahead only for a bug he would hit.
- The eyes are real: after every push, run the screens job on yantar and
  read the pictures before calling anything done. A change that cannot be
  seen is verified by the simulator build succeeding.
- The house door (`ghar/app.py` in the chintan repo) may grow a door when
  the app needs one; keep the gate, keep it read-only unless the item says
  otherwise, restart the service, and note the door here.
- TestFlight: the nightly job ships at 03:00 Mountain. A sprint fires a
  TestFlight build itself only when the change is something he would notice
  on the phone and no build has gone up in the last four hours, and never
  while it knows of a defect a person would see (the house's steer,
  2026-09-27): mend it first or say SHIP: no.
- Never touch Randhawa or Bhullar. No third-party code, no analytics, no
  crash reporting, no phone-home. Only the one host. The brief in BRIEF.md
  binds this file.
- Commits say what changed for the person, not the code; one commit per
  sprint; the ledger line names the commit.

## How a sprint runs (since 2026-09-22 evening)

On yantar, the Mac that builds it, in one job (`.github/workflows/sprint.yml`,
the brief `Chintan/SPRINT-BRIEF.md`): the hand builds and photographs the app
on the machine as many times as its cycle allowance says (`scripts/see.sh`),
commits, the job pushes, keeps the last look, and ships to TestFlight when
the sprint says a person would notice (`scripts/ship.sh`). The house
(`ghar sprint` on chintan) holds the gears, the gate on the usage meters,
and the fresh-eyes review: every third sprint a reviewer that did not make
the change compares the last two looks against this vision and world-class
design principles and says improving, flat, worsening or enough; worsening
stops the sprints until the maintainer's word, enough rests them until a
named time, flat slows them. The nightly TestFlight build stays as the
catch-all. No empty runs (Prab, 2026-10-07 07:10): since that morning a
clocked sprint runs only on a steer a person or the house has named, a
thing to build with something to see; with no steer the gate stays closed
whatever the gear says, and the reviewer's fix is kept for the house to
read rather than becoming the next steer by itself. The house's check that
morning: six of the last fourteen runs shipped, the verdicts ran improving,
enough, flat, and the last four runs were polish on the Mac wall's label and
a simulator stall that was not the phone's.

## The eyes, deeper (Prab, 2026-09-23 02:55, the study line)

His word, at three in the morning: swiping between screens and the general
UX "seems janky"; the icon needs the polish the app now has; the deeper UX
is haptics and touch to reveal ("the thing itself can be extremely short and
aesthetic until pressed, at which point the user gets haptic feedback and a
bubble showing more details"); and above all "we will need a much better
way of doing this than screenshots ... question the underlying meta layer
and how to improve it, then the actual thing itself." So the loop grows
eyes for motion, feel and the lived experience, in this order:

1. **The walk** (`scripts/walk.sh`, an XCUITest target `ChintanWalk`): a
   scripted walk through the app that swipes between tabs, scrolls each
   shelf, opens a leaf, presses and holds what reveals, types a word in a
   room, turns the phone dark, and photographs every state it passes
   through, not just the three resting tabs. `xcrun simctl io recordVideo`
   runs under it so the transitions exist as a film; the job keeps the film
   and a contact sheet of frames (every 250 ms across each transition) that
   the hand and the fresh eyes can read. see.sh stays for the quick look.
2. **The numbers Apple uses**: hitches. Instruments' Animation Hitches
   template through `xctrace record` over the walk, exported to one line
   per screen: hitch time ratio in ms per second. Apple's own bar: under 5
   is good, over 10 is a visible jank. A sprint that touches motion prints
   the before and after ratios in its ledger line; the review reads them.
   Add `XCTOSSignpostMetric` scroll and animation metrics to the walk when
   the hitch export is in.
3. **The audit**: `XCUIApplication.performAccessibilityAudit()` (iOS 17)
   on every screen in the walk: contrast, dynamic type, hit targets,
   element descriptions. Its findings are a list, not a picture, and each
   one is a real defect a person would feel. Zero findings is the bar.
4. **His phone, the only judge of feel**: haptics and the weight of a
   gesture cannot be seen in a simulator. Two doors close the loop. (a)
   MetricKit: the app subscribes to `MXMetricManager` and posts each daily
   payload to `POST /v1/metrics` on the house door (launch times, hang
   rate, scroll hitch ratios, from the device itself; the house files them
   and the review reads the trend). (b) His word from inside the app: a
   long press on the museum label anywhere opens "a word for the house", a
   one-line composer; what he types goes to `POST /v1/word {"screen": ...,
   "text": ...}` and becomes the next sprint's steer, logged, so the lived
   experience is the signal and he never has to leave the app to say "this
   swipe is janky".
5. **The rubric widens**: the fresh-eyes review reads the film's frames,
   the hitch ratios, the audit list and his words alongside the stills,
   and judges motion (does a transition feel like one continuous surface),
   feel (does a press answer, does a reveal breathe), and the walk's
   honesty (does every state it passes look designed).

The likely cause of the jank tonight, for the hand to confirm with the
numbers before touching it: each tab draws its own copy of the painting, so
a swipe decodes and lays out a full-screen image again; the fix is one
painting layer under all tabs (decoded once, cached, `.drawingGroup()` or a
prerendered UIImage at screen scale), the tabs as content over it, and a
page-style swipe between them with the standard iOS spring. The HIG is the
standard for the rest: the system tab bar's gestures and timings, standard
spring animations (`.snappy`, `.smooth`), `.sensoryFeedback` (iOS 17) for
haptics with the system's own kinds (selection on a tab, impact soft on a
reveal, success on done), a reveal as a plaque that grows from the thing
pressed with `matchedGeometryEffect`, never a modal.

## The roadmap, in chunks (2026-09-22 19:44; each chunk is a few sprints)

Take them in order; a sprint takes the next slice of the open chunk. The
chunk is done when the fresh-eyes review says so against the look above.

0. The eyes, deeper (next, before more polish): the walk with its film and
   contact sheet (built, sprint 10: `bash Chintan/scripts/see.sh --walk
   /tmp/see/walk` until the sprint job's tool list names walk.sh itself),
   the hitch numbers (built, sprint 11: the walk prints them; Instruments
   has no hitches on the simulator, so the app meters its own frames),
   the audit (built, sprint 12: `see.sh --walk --audit OUT` runs it alone;
   the contrast findings waived by name, sprint 13; the largest text
   seen and fixed, sprint 14, `see.sh --large`; left: the unnamed
   full-screen element, and the label's and bubbles' dynamic type
   readings, see the ledger); the house builds
   `/v1/metrics` and `/v1/word` (live 09-23 03:30); the app's MetricKit
   subscriber and the long-press "a word for the house" come with chunk G.
   The look folder whole (sprint 81, the reviewer's fix of 2026-10-11):
   `see.sh --evidence OUT` takes the stills, then writes OUT/EVIDENCE.txt
   with the look door's answer (its body kept as look-door.json when it
   answers), the walk under OUT/walk (contact sheets, hitch lines, audit
   list) and, when a Swift file with Mac code or wall.sh changed since
   origin/main, the wall's own drawings under OUT/wall. The brief takes every
   final look this way. Left: the wall branch seen running (sprint 81 changed
   no wall file, and SEE_WALL=1 needs a prefix the job may not run).
   The audit at the largest text (sprint 82): Home's date stands whole under
   the head's names at the accessibility sizes (its weekday had hidden under
   The feed); the Study's stamps, his words, the feed's two names and the
   date seen growing at the largest text (`see.sh --large`), and their
   readings waived by identifier in ChintanAudit with the reason, as are the
   Study's two that name no element (the composer). Two audits in a row read
   zero (/tmp/see/3 and /tmp/see/last), so the audit item is done; a new
   finding is a defect again.
A. The canvas (now). The palette re-cut to the look (bone, lamp black,
   graphite, gilt hairlines; the brown gone from every screen and the
   asset catalog); the tab bar drawn on the art; the painting under every
   tab with the right surface for its text; the rings under Home named
   from `/v1/pulse` or removed; the cut-off to-do line fixed. Slices: 1)
   palette and tab bar, 2) Board and Study get the painting and a surface,
   3) rings and the label. All three slices built (sprints 4 and 5); the
   chunk waits on the fresh-eyes review. Next, B.
B. The board on the canvas. Today, This week, Later on leaves over the
   picture; a thing done lifts off (`POST /v1/done`, house side to build
   when this chunk opens); the why on tap; the empty board is the painting
   alone with one line. The day card's philosophy, nothing more. Slice 1
   built (sprint 6): the shelves by date, the why on tap, Done in the app.
   Slice 2 built (sprint 7): the list ends cleanly above the tabs, and
   This week closes on Sunday. Slice 3 built (sprint 8): leaves by day.
   Left: the house side of `POST /v1/done` (in the chintan repo, not
   buildable from yantar's sprint; then see a thing lift off). The app side
   of B is whole; the next buildable slice is C.
C. The study, three voices. The conversation legible over the painting
   (ink on a plaque or glass, never a raw bubble on the picture); the
   voice chosen at the top the way a gallery names its room: chintan,
   darban, yaar; history kept per voice; a thinking state that breathes;
   time stamps; failures said plainly; retry; the composer above the
   keyboard. Uses `to` on `/v1/say` and `/v1/voices` (house side live
   09-22 evening). Slice 1 built (sprint 9): the three rooms named at the
   top, history per voice, `to` sent, the empty room in the voice's own
   line, the thinking mark breathing. The composer above the keyboard, and
   the keyboard put away by a drag, seen in the walk (sprint 10). Time
   stamps and retry on a failed word built (sprint 22). A word left
   waiting taken up again on opening (sprint 23): the phone keeps each
   word's id until its reply lands. C is whole on the app side; left, the
   house's: adopt the phone's `id` on `POST /v1/say` (shape in sprint 23's
   line), so a word whose app was closed inside the first 280 seconds is
   found too.
D. The house. CUT (his word, 2026-09-24 04:46, seeing the fourth tab:
   "I don't understand the point of the house vs the home, the speedometer
   circles on the home tab already give me highlights of the usage so I
   don't see the point of the house tab, remove"). Sprint 21 had built it
   (the voices as marks, the meters as bars, the last round); the house
   took it out the same hour, with the `/v1/household` door it had asked
   for, never built. The household's state stays the rings on Home and
   darban's word at the door; the system is felt, not displayed. Do not
   rebuild a house tab, a status page or a dashboard under any name.
E. The collection. The painting alone on tap (label away, pinch to look);
   the subcontinent's art and architecture woven into the rotation (house
   side: Cleveland as a second source and the Indian and Sikh themes live
   09-22 evening; architecture next); a keep gesture that files today's
   painting in the vault's baithak; yesterday's painting one swipe away.
   The painting alone built (sprint 38): a tap on Home's bare picture puts
   every page, its shade, the bar and the clock away (ContentView's `alone`,
   asked for through `\.paintingAlone`); a pinch looks closer from where the
   fingers began, to four times, and springs back when let go; a tap
   anywhere brings the wall back. `see.sh OUT jharokha@alone
   jharokha@alone-back` (the second opens alone and comes back after two
   seconds). The black clock after coming back mended (sprint 39): the
   clock's style is the app's (Info.plist, light content, no screen asked),
   hidden alone through UIApplication's own switch (ContentView's Clock);
   a screen's `.statusBarHidden` or style is now ignored, so never add one.
   Yesterday's painting one swipe back built (sprint 40): the Gallery keeps
   the work that stood before today's when the house's shelf moves on a day
   (Caches/paintings/yesterday.json and its picture); alone, a swipe right
   walks back, left walks on, stopping at either end (`Gallery.turn`), and
   the label letters "Yesterday" in gilt. `see.sh OUT jharokha@alone-yesterday
   jharokha@alone-yesterday-back` stages a yesterday from the shelf's last
   picture. Left: seen on his phone the morning after the shelf first moves.
   The keep gesture built on the app side (sprint 41): alone, a press and
   hold posts `/v1/keep` (Gallery.keep) and a line on a mount at the
   painting's foot answers for three and a half seconds; the phone keeps
   only the ids the house took (UserDefaults gallery.kept). `see.sh OUT
   jharokha@alone-kept` stages the yes, `jharokha@alone-keep` asks the
   house for real. The line moved off the work into the foot's safe area,
   above the home indicator, which steps away while alone (sprint 42); the
   walk films the turn on, the turn back and the hold (`--keep-staged`, so
   the walk's hold never files a work; sheets alone-turn-on,
   alone-turn-back, alone-hold). Left: the house's door (sprint 41's line),
   then seen on his phone. E is whole on the app side; no further
   collection slice before the next open run goes to the Board's bodies or
   the audit (the house's steer, 09-27), then F's version line. The Board's
   bodies mended (sprint 51); the audit's unnamed full-screen element found
   and gone (sprint 52, 20 findings to 10). The Study at the largest text
   mended (sprint 53: the send mark grows, the prompt reads whole); the ten
   stand, each named in sprint 53's line as the audit's own reading, not a
   defect in the pictures. The version line built (sprint 54); waive the ten by
   name in ChintanAudit only when a sprint has room, not before it.
G. Feel. Haptics on every gesture that deserves one (`.sensoryFeedback`,
   system kinds only); touch to reveal everywhere a thing is short: a leaf,
   a meter, a label, a room name grows a plaque with the detail on a press
   and hold, with a soft impact, and folds back; the swipe between tabs as
   one continuous surface over one painting; the long-press "a word for
   the house"; the MetricKit subscriber. Judged by the walk's film and the
   hitch numbers, and by him. Slice 1 built (sprint 13): one painting
   under paged tabs, a swipe between them, the selection haptic on each
   arrival. The stall on every turn of a page found and gone (sprint 21);
   with no test hand, a turn is 7.6 ms/s. Left in slice 1: the walk's own
   numbers are now mostly the test hand reading the accessibility tree;
   read them against the no-hand lines, and first visits (28.6) next.
   Slice 2 begun (sprint 15): touch to reveal on Home's rings, with the
   soft impact. A thing on Home held, sprint 16 (ThingPlaque). A room name
   and the label held, sprint 33 (the Study's roomPlaque, Home's
   LabelPlaque; `see.sh OUT study@held jharokha@label`); place a plaque in
   the layout (an overlay with padding), since an alignment guide inside an
   overlay's `if` was not honoured. The word for the house built (sprint
   34): the held label's plaque ends in a framed gilt line, "A word for the
   house"; slid onto and let go there, a one-line composer rises over the
   painting alone and posts `/v1/word` {"screen": "home", "text"}
   (HouseWord.swift; `see.sh OUT jharokha@onword jharokha@word`). The word
   from every screen and by VoiceOver built (sprint 35): the Board's heading
   held grows a plaque with the week in one line and the same gilt line, the
   Study's room plaque ends in it too (screens "board", "study"); WordLine
   and the wordStage modifier in HouseWord.swift carry the line and the
   composer for all three; the label on Home is one VoiceOver card, and the
   label, the heading and each room carry "A word for the house" as an
   action (`see.sh OUT board@held board@onword board@word study@onword
   study@word`). The turn's stall that came with it found and gone (sprint
   36): a page holding `@GestureState(resetTransaction:)` cannot be compared
   by SwiftUI, so every update of the pager lettered it again; each page is
   now `.equatable()` in ContentView (Home and the Board always equal, the
   Study by `open`). Any new input on a page goes into its `==`. The Board's
   held plaque rebuilt: a leaf's width, opaque, on a dimmed board with the
   shelves stepped back. The walk slides onto the word on the Board (the
   heading, identifier "heading") and in the Study (darban's name), and the
   MetricKit subscriber is built (sprint 37, Metrics.swift, `POST
   /v1/metrics`). Left: seen on his phone (the simulator never gets a
   payload; the first comes a day after install), the house filing them and
   the review reading the trend; and the board scroll's test-hand number
   (28.7, not the heading's hold: 26.2 without it), which wants a board
   scroll window in the no-hand walk (HitchMeter.walk) before anything is
   touched for it. Left too: the stall on the first turn of the no-hand
   walk, confirmed and read from its stacks (sprint 61, `see.sh --hitches
   --sample OUT 3`): 801, 130 and 820 ms. Not the haptic. The Board is the
   first page drawn through RenderBox, and its first frame pays twice on the
   main thread, both times waiting on the simulator's Metal server: RenderBox
   making its device (about 100 ms), then the packed texture its offscreen
   effects draw into (about 690 ms; the heading's shadow, the plaques'
   shadows, the faded-edge mask). Three warm-ups a moment after launch were
   measured and none moved the median (121 before; 110, 106, 110 after): a
   shadowed drawn point takes the device off the turn but not the texture,
   and a full-screen unseen copy of the effects made neither. All reverted.
   Since both waits are `MTLSimDevice` round trips, the stall may be the
   simulator's alone; read the phone's own hitch ratio from MetricKit before
   building anything more for it. G is whole on the app side otherwise.
   The phone's own evidence (sprint 84, the house's steer): MetricKit filed
   one 13.4 s resume on 2026-10-17 with peak memory at 306 MB. The return is
   now sampled on yantar (`see.sh --resume OUT [RUNS]`: Home with the feed
   open and every card's picture drawn, put behind Settings, brought back
   under `sample`, the footprint read behind and back). The simulator's main
   thread on the return is light (about 1 s of late frames, SwiftUI's
   layout, none of the app's own work heavy), but the memory was not: the
   feed held every card's picture drawn for the whole session, 337 MB behind
   another app, peak 620. Now a few cards' worth by their bytes and none
   while away, the shelf drawn only for the last three works shown, and
   Health's rows lettered and encoded off the main thread: 121 MB behind,
   peak 195. Left: the phone's next MetricKit days, resume time and peak
   memory, read against 13.4 s and 306 MB; the simulator cannot run the
   senses, so Health and Motion on the return are read only there.
H. The guest book (Prab, 2026-09-23 07:15, his word: "a running list of
   actual humans who visited, where from, and if I want I can click on it
   and it shows me details of where all they went and how much time they
   spent on which page"; a panel beside the three tabs, not a fourth; "we
   can remove it if it doesn't hit"). Built by the house 09-23 morning:
   `Visitors` lettered at the head of Home opens a sheet on glass over the
   painting; one leaf per person (place, network and kind of line, visits,
   pages, time, returning), shelves This week, This month, Earlier; a leaf
   opens the person: the device, languages, the proxy tell, then each
   visit as a leaf with its pages in order and the seconds on each, and
   any link followed out. The data behind it was put through the wringer
   the same morning: 1,120 sessions since May, 43 percent bots and 7
   percent datacenters (left out), 146 plausible people, 86 distinct;
   only a quarter carry the deep client signals, so the person's line
   leans on city, network kind, pages and time, which are always there.
   Next slices: a mark on Home when someone new has come since he last
   looked; the site's own page names instead of paths. The mark built
   (sprint 55): a gilt point after Visitors on Home when anyone's `last` is
   past the last opening of the book (UserDefaults visitors.looked, set when
   the book loads, never set means nothing is new), and the same point hung
   in the margin of each of those leaves in the book; `see.sh OUT
   jharokha@newcomers jharokha@book` read the book as if opened a month ago.
   The page names built on the app side (sprint 56): each step letters its
   `title` when the house sends one, else the path in words; `see.sh OUT
   jharokha@person` opens the book on whoever read the most. Left: the
   house's `title` on each step (sprint 56's line), then H is whole.
E2. The shelf (Prab, 2026-09-23 07:15: "toggle to the next art ... some
   dozen or so artworks that remain downloaded for offline use, easily one
   of my favorite features"). Built by the house 09-23 morning: the house
   pre-picks fourteen days (chintan-painting.timer 04:30, `ghar painting
   fill`), the Gallery keeps the whole shelf on the phone (pictures in
   Caches/paintings, the list in shelf.json), opens on the phone's own
   copy before the house answers, and "next" under the museum label turns
   to the next painting with a soft tick; his choice holds for the day.
   Next slices: a swipe on the picture as the turn; yesterday's one turn
   back; the keep gesture (E).
I. Home is today (Prab, 2026-09-23 20:05; next after the open slice). One
   screen, the calmest place in the app: the painting; the date and the
   day's line from the house (its first sentence now says where he is when
   the phone has said: at home, at work, out); today's things only, each
   title cut to the fewest words that carry the most (the consequence and
   the hour in the title itself when they matter, "Dentist, call, before
   5" not "Call the dentist about moving the cleaning to next week"); the
   meters as small rings placed neatly below, together, never floating on
   the art; the week and everything later leaves Home for the Board. The
   sprint measures Home by how much painting is visible with nothing
   pressed, and by the label reading in one breath. Built (sprint 17):
   today and past only, each thing in the phone's own cut ("Dentist,
   call") with its hour apart in gilt, the rings and the label under a
   gilt hairline. Since 2026-09-24 (his word at 03:56) the rings, the
   hairline and the label stand on the bar itself, a foot below the scroll,
   so the day's lines sit lower and the painting has the height of the
   screen. `GET /v1/titles` live 09-25 08:50; the day's line gone on his
   word the same morning, the date alone leads. The phone's own cut
   matches the house's and the date and things read as one label (sprint
   26). The accessibility sizes mended (sprint 55): the hour stands under
   its title, and a thing held hangs its plaque from under Visitors and
   grows down (`see.sh --large OUT jharokha@day jharokha@t2`; `day` stages
   an invented day of three things). I is whole on the app side.
J. The Board by day. This week broken by day, one gilt date per leaf as
   now, Later for the rest combined (one shelf, undated things and the
   weeks beyond, sorted by date); the title rule of I applies everywhere.
   The title rule built on the Board and in Home's held plaque (sprint 18,
   both prefer `/v1/titles`); the shelves and the Study's rooms stand on a
   smoked mount (`.mount()`) against a bright picture. The days built
   (sprint 19): Today, Tomorrow, then each weekday left through Sunday on a
   shelf of its own, Later for the rest; the date mark only where the
   shelf's name is not the day (Later, a thing past). J is whole.
K. The picture edge to edge. Every picture from the house is already the
   phone's frame (1179 by 2556). The composition since 2026-09-24 (his word
   at 03:56, seeing Portrait of an Officer drawn out tall on Home: keep
   "the original aspect ratio and somehow make it edge to edge", with
   "reflections on all sides"): the work whole at the frame's width, never
   stretched, never cropped, sitting high (three tenths of the free height
   above it), and the frame filled to its edges with the work's own
   reflection on every open side, as in a mirrored case, the reflection
   softened and dimmed and darker toward the edge so the work reads as the
   work. The scan's border (a black line, a mount, a miniature's page) is
   trimmed by the house before composing. Only works at least 1.25 tall for
   their width are picked, so the mirror never outweighs the work. Each
   record carries `fit` (the composition's name, "mirror") and its picture
   path carries it too (`/v1/paintings/ID.mirror.jpg`), so a recut picture
   is a new key and a new URL to the phone and its caches; the app keys its
   kept pictures by id and fit. The app shows the picture edge to edge with
   scaledToFill and no offset of its own, keeps its scrim, and keeps its 4
   percent trim (it now cuts only the mirror's edge). Before 09-24 the
   composer cropped from a little above the middle, and a bug in it (the
   height forced up to the frame's) stretched every work shorter than the
   frame; the ledger of sprint 17 had named the officer. Three museums, a
   seen ledger, no repeat within a year.
L. Where he is. CoreLocation with significant-change monitoring (the
   phone wakes the app a handful of times a day, near free on battery), the
   When In Use then Always permission asked in the house's own words on the
   Settings tab, never at launch; each fix posted to `POST /v1/location`
   {"lat","lon","acc","at"} and forgotten by the app; the reply names the
   place (home, work, out) for the app's own use. The house never sends a
   coordinate anywhere and learns the places from the hours alone. App side
   built (sprint 20): "Where you are" on the Settings sheet, the phone's
   choice kept apart from the permission, a fresh fix on opening the app at
   most every 15 minutes, the place last named shown there. Left: seen on
   his phone (the simulator's eyes never post), and the place on Home
   itself once the house's day's line carries it.
M. The icon. Built by the house 2026-09-24 05:04 on his word ("as classy
   as the app is now ... I did the concept, the colors just feel cheap ...
   how crazy is it for the app icon itself to change as works of art
   randomized to fit this frame, and have it be different every time with
   new builds, so it's never constant"). His jharokha kept as the concept,
   the saffron and paper gone: the pointed arch as a gilt hairline frame
   with a gilt sill on lamp black, and through the arch a work of art,
   cropped close and high (the face), from the shelf. A phone cannot change
   its own icon quietly (an alternate icon rings a system alert every
   time), so the icon is cut per build: `GET /v1/icon.png?seed=BUILD` on
   the house (painting.py `icon`, the work chosen by the build number from
   the shelf's forty or so), fetched by ship.sh before the archive, the
   checked-in icon (a Velázquez) standing when the house is out of reach.
   Every build, nightly or a sprint's, carries a new work; the icon on his
   phone changes as often as TestFlight installs. makeicon.swift retired.
   Since 2026-10-11 (his word, after the cycle audit: four identical builds
   had gone out with nothing but a new icon) the nightly ships only when
   Chintan/ changed since the annotated tag `chintan-shipped` (its .md
   files aside) or that tag is 30 days old; ship.sh moves the tag after
   every upload, a hand run always ships. The icon cannot turn without a
   build: the private call that silenced the alternate-icon alert broke in
   iOS 26.1. The widget is the living art; a new icon means a new app.
   Left: seen in the home screen grid on his phone beside Apple's own; the
   dark and tinted variants (iOS 18) if he wants them; a title on the
   TestFlight card is Apple's, not ours.
N. The senses (Prab, 2026-09-24 18:50, at the door, verbatim: "it's worth
   passing on to chintan to detect it somehow via the chintan/Prab app, both
   activity and location and as much data as we can squeeze out because it's
   an audience of 1 and it's the opposite of protecting data, i want to export
   as much data out and analyze it in real time as possible via my iphone.
   other apps, usage, location, health, anything and everything apple allows,
   the app should suck in, maybe clean and aggregate on device as needed so we
   don't hoard junk, but we should use the opportunity to extract as much as
   possible, as a side benefit to which you can know when i'm on the phone and
   when i'm not, among other things"). The app is the phone's sensor for the
   house: everything Apple lets an app read, read; cleaned and folded on the
   phone; posted to the one host; forgotten by the phone. The house keeps what
   it reads (BUTLER 14: every stream ships with its sweep). Nothing here is
   shown in the app beyond the Settings room that turns each sense on; the
   system is felt, not displayed (D).

   What Apple allows, plainly, so no slice chases a wall:
   - HealthKit: every type Apple lets an app read. Steps, distance, flights, active and
     resting energy, heart rate, resting heart rate, HRV, walking heart rate
     average, VO2 max, respiratory rate, blood oxygen, wrist temperature, sleep
     analysis with stages, stand hours, exercise minutes, workouts, body mass
     and body fat, headphone
     and environmental audio exposure, time in daylight, mindful minutes,
     walking steadiness and the gait set, blood glucose or pressure if a
     device ever writes them. HKObserverQuery plus enableBackgroundDelivery
     wakes the app when new samples land (hourly for most types); anchored
     queries so only new samples travel, the anchor per type kept in
     UserDefaults. The HealthKit capability needs no Apple approval.
   - CoreMotion: CMMotionActivityManager history (seven days queryable:
     stationary, walking, running, cycling, automotive, with confidence, as
     segments) and CMPedometer by interval (steps, distance, floors, pace,
     cadence). No background needed: on every wake, query since the last
     anchor.
   - CoreLocation: significant change (built, L) plus CLVisit monitoring
     (arrivals and departures with the dwell, near free), posted as a fix with
     "kind": "visit" and "dwell" seconds. The house learns places from hours,
     never sends a coordinate anywhere (where.py).
   - The phone's own state, at every scene change and every wake: foreground,
     background, wake, unlocked or locked (isProtectedDataAvailable), battery
     level and charging, low power, thermal state, network kind (wifi,
     cellular, none), audio route (headphones or not), motion from the last
     activity segment. POST /v1/phone, live on the house since 09-24 evening.
   - Wakes the app can earn: HealthKit background delivery, significant
     location, visits, BGAppRefreshTask (opportunistic) and a nightly
     BGProcessingTask for the heavier folds; each wake drains the anchors and
     posts its batches inside thirty seconds under beginBackgroundTask. No
     APNs until his hands give a key (F).
   - The walls, said once: Screen Time's per-app usage cannot leave the phone
     (DeviceActivityReport is a sealed extension, no network, no shared
     container); DeviceActivityMonitor gives only threshold events and its
     Family Controls distribution entitlement is an Apple request form (his
     hands, weeks) before TestFlight will carry it. No app can see which other
     app is open, whether the screen is on, or another app's notifications.
     So "on the phone" is inferred, never seen: the app in the foreground, a
     wake that finds the phone unlocked and moving, or a Shortcuts personal
     automation ("App opened", run immediately) that posts
     {"event": "app", "app": "Safari", "source": "shortcut"} to /v1/phone.
     He found a Shortcut fiddly once (PHONE.md, 09-01), so the automation is
     offered once in the Settings room's words and never chased.
   - Cleaning on the phone, so the house never hoards junk: heart rate to
     five minute mean, min and max; steps by hour; sleep as stages with spans;
     motion as segments; location as places and visits; raw samples never
     travel twice. Never a coordinate, a place name or a health number in a
     commit message, a screenshot or a ledger line.

   The doors (house side, chintan repo, live 09-24 evening; shapes below are
   the contract): POST /v1/phone {"event": "foreground"|"background"|"wake"|
   "unlocked"|"locked"|"app", "at": ISO8601, "unlocked": bool, "battery": 0..1,
   "charging": bool, "lowPower": bool, "thermal": "nominal"|"fair"|"serious"|
   "critical", "network": "wifi"|"cellular"|"none", "audio": "headphones"|
   "speaker"|"none", "motion": "stationary"|"walking"|"running"|"cycling"|
   "automotive"|"unknown", "app": NAME, "source": "app"|"shortcut"}, all but
   event optional. POST /v1/health {"samples": [{"type": HK identifier string,
   "start": ISO, "end": ISO, "value": number, "unit": string, "source": device
   name, "meta": {..} optional}]} in batches of at most 2,000. POST /v1/motion
   {"segments": [{"start": ISO, "end": ISO, "activity": string, "confidence":
   "low"|"medium"|"high", "steps": n, "distance": m, "floors": n}]}. Every
   post answers 200 {"ok": true} (the senses answer "filed": n); a 4xx means
   the shape is wrong, never retry it; a network failure keeps the anchor so
   the next wake carries it.

   The Settings room "The senses": one leaf per sense (Health, Motion, Where,
   The phone's word), each in the house's words like "Where you are", the
   choice kept apart from the permission, asked there and never at launch;
   Info.plist carries NSHealthShareUsageDescription, NSMotionUsageDescription
   and the location strings in the same voice. The privacy claims stay
   literally true: one host, nothing kept on the phone but anchors and the
   word.

   Slices, in order: 1) the phone's own word: /v1/phone on every scene change
   and wake (foreground, background, wake with unlocked, battery, charging,
   lowPower, thermal, network, audio), plus the Settings leaf that says what
   it does and lets him stop it; small and whole, and the house's `ghar desk`
   reads it the same day. 2) HealthKit: the read set above, background
   delivery, anchored batches to /v1/health, the Health leaf. 3) CoreMotion
   history and pedometer to /v1/motion, the Motion leaf, and "motion" on the
   phone's word. 4) Visits on Where. 5) The background tasks and the nightly
   fold, then the Shortcut offered once in the room's words.
   Slice 1 built (sprint 24): PhoneWord.swift, "When you are on the phone"
   on the Settings wall, on from the first launch; the rooms stand one under
   another for now, gathered under "The senses" when Health joins them.
   Left in slice 1: seen on his phone (the simulator's eyes never post), and
   `ghar desk` reading it. Next: slice 1b, then slice 2, HealthKit.

   Slice 1b, Prab's word 2026-09-24 19:23 ("can it read wifi names and location
   ... so you know when i'm home"), before slice 2: the phone's word carries
   "ssid" (the Access WiFi Information entitlement in the target, no Apple
   approval; NEHotspotNetwork.fetchCurrent needs location When In Use, so this
   rides on the Where leaf's permission and is empty until it is granted) and
   the app posts fixes to POST /v1/location {"lat","lon","acc","at"} on every
   wake and on CoreLocation significant changes (the door is live; the house
   pins home from the first fix that lands while the phone is on the home LAN,
   where.py, and reads the home wifi's name from the word, desk.py; the name
   itself lives in the house's state, never in the app or a commit). The Where
   leaf in The senses asks for location in the house's words, When In Use
   first, Always offered in the same leaf for the visits and wakes of slice 4.
   Slice 1b built (sprint 25): "ssid" on every word once location is
   granted, the entitlement in Chintan.entitlements, a wake's word sent
   before its fix; fixes on opening (at most every 15 minutes) and on
   significant changes, as L built them. Left: seen on his phone, and the
   first archive with the entitlement (cloud signing adds Access WiFi
   Information to the App ID; if ship.sh ever refuses it, turn it on for
   Prabhchintan.Chintan on the developer site, his hands once). Next: slice 2,
   HealthKit.
   Slice 2 built (sprint 27): Health.swift, "How you are" under a new
   heading "The senses" on Settings; the read set above, totals by the hour and the heart by five minutes as
   Health's own statistics (resent while the last six hours fill), the rest
   anchored; observer queries with hourly background delivery; the
   HealthKit and background-delivery entitlements. Left: seen on his phone
   (the simulator's eyes never post), the house's upsert of the folded rows
   (sprint 27's line), and the first archive with the entitlements. Next:
   slice 3, CoreMotion.
   Slice 3 built (sprint 28): Motion.swift, "How you move" last under The
   senses; the history folded into segments on the phone and posted to
   `/v1/motion` on opening and on every wake the others earn, the walks with
   the pedometer's steps; "motion" on the phone's word. Left: seen on his
   phone (the simulator has no motion and never posts). Next: slice 4,
   visits on Where.
   Slice 4 built (sprint 29): visits on Where, with the always permission
   only; each place he stays told to `/v1/location` on coming and again on
   leaving with its dwell; a visit the house missed held in memory only
   until the next send. Left: seen on his phone, and the house reading
   "kind" (sprint 29's line). Next: slice 5, the background tasks and the
   nightly fold, then the Shortcut offered once.
   Slice 4b built (2027-01-01): the house's named places watched by iOS
   itself (CLMonitor), each coming and going told to `/v1/location`. Left:
   a real crossing on his phone, above all one that wakes an app the system
   had ended; the simulator proved it in front and behind another app only.
   Slice 5 built, the wakes (sprint 30): Wakes.swift, an app refresh asked
   for half an hour on and a processing run each night from 02:00 on the
   charger with a network; each says "wake", drains Motion, then Health
   (25 s a refresh, 8 min a night). Left: seen on his phone (the simulator
   never posts; the house's desk should show wakes with no foreground
   around them), and the Shortcut offered once, which should be an App
   Intent ("Tell the house an app opened", its app a parameter, run without
   opening chintan, posting {"event": "app", "app", "source": "shortcut"}
   to /v1/phone through PhoneWord) so his automation is two taps, not a
   hand-built web request with the house's address in it. Built (sprint 31):
   AppOpened.swift, the intent in Shortcuts with its app as text, and "Which
   app you open" on Settings under the phone's word, with Open Shortcuts.
   Left: seen on his phone (the simulator's eyes never post; an automation
   is his hands once), and the house's desk reading "app" words. N is whole
   on the app side; next, F's pressable actions, then G.
F. Settings and the edges. The health dot; settings one tap away; a
   version line; then on his word a widget (App Group, extension target),
   notifications (an APNs key, his hands), Siri. His steer (2026-09-24):
   when Settings is next touched, its actions should look pressable (not
   bare gilt words) and its wall should stand on the painting like every
   other surface, not on plain bone or lamp black. A defect to fix then
   (seen sprint 28, `see.sh ... settings@move`): scrolled, the wall's text
   runs under the transparent bar and through Done and the title. Tried and
   dropped: `.toolbarBackground` (SwiftUI's own appearance replaces Theme's,
   the serif titles go and a grey rule comes) and a zero-height ground
   overlay ignoring the top safe area (no effect). Fixed (sprint 30): the
   sheet draws its own head (Done, the serif title) on the ground above the
   scroll, no navigation bar at all. Pressable actions and the wall on the
   painting built (sprint 32): the sheet hangs on the day's painting, each
   room named on a mount with its words on a plaque, every action a framed
   gilt label (SettingsAction's Framed style) with the selection tick. The
   steer is whole. The band under the head gone (sprint 33): the head is a
   dark ground held through Done and the title, then dissolving
   (PaintedGround's headHold). Left of F: the version line, then a widget,
   notifications and Siri on his word. MetricKit built (sprint 37). Next:
   the version line, the smallest open thing here; the rest waits on his word.
   The version line built (sprint 54): Settings closes on a colophon, the
   build number and the day it was made (`see.sh OUT settings@foot`). Left
   of F: notifications and Siri, on his word only.
   The widget came on his word and is its own chunk, Q.
   Notifications, his yes of 2026-12-27: the app side built (Push.swift).
   Two kinds and no other, nothing made on the phone, no Time Sensitive, no
   Live Activity, one line in Settings. Left: the house's sender and its
   token door, then a real push seen on his phone. After that, Siri, on his
   word only.
   THE CONTRACT the house sends by, exactly as the app reads it:
   - The token: `POST /v1/push/token {"token": hex, "env": "production" or
     "sandbox", "build": N}`, N a number (the UTC minute of the build).
     Answer any 2xx once kept. Told when the token, the build or the house's
     address is new, and again at each opening until a 2xx; a 404 or 405 is
     silent. Any other 4xx is not kept as heard either. A TestFlight build
     says production: send to api.push.apple.com; sandbox is
     api.sandbox.push.apple.com. Apple's 410 means the token is dead: drop it.
   - Headers on both kinds: `apns-topic: Prabhchintan.Chintan`,
     `apns-push-type: alert`, `apns-priority: 10`. `apns-collapse-id` (64
     bytes at most) lets a second word on one thing replace the first.
     No `interruption-level`, no `content-available`, no `mutable-content`.
   - LETTER: `{"aps": {"alert": {"title": "...", "body": "..."}, "sound":
     "default", "badge": 1, "category": "LETTER"}, "issue": 66}`. `issue` is
     the letter's number. A tap opens that issue: from the phone when it holds
     it, else asked of `/v1/letter`, so send only once that door serves it.
   - BOARD: `{"aps": {"alert": {...}, "sound": "default", "badge": 1,
     "category": "BOARD"}, "row": "Return the library books, due back today
     📅 2026-12-27"}` (one line, wrapped only here). `row` is the row's id,
     and the id is the line itself: byte for byte what `/v1/board` prints
     after `- [ ] `, date mark and all, since that is what `/v1/done` takes.
     A tap opens the thing on its own small sheet; Done, there or on the
     notice, sends `POST /v1/done {"text": row}`. Unheard,
     or a 404, it waits on the phone up to two days and is sent again, so a
     second done of one line should answer 2xx; any other 4xx lets it go.
   - From the build of 2026-12-29, his word that day (take what is not a
     conversation off Telegram): BOARD carries three acts, Done, Tonight and
     Tomorrow. WORD is one plain line, `"category": "WORD"` with `"id"`
     beside `aps`; a tap opens Home; the house rewrites it in place with
     `apns-collapse-id` and ends it with `apns-expiration`. SIGNIN is a
     sign-in to check, `"category": "SIGNIN"` with `"id"` ("SERVICE|stamp"),
     acts Me and Not me (Not me asks for the unlock first). Every act but
     Done goes `POST /v1/push/act {"kind", "act", "row" or "id"}` with act
     one of TONIGHT, TOMORROW, ME, NOTME; kept on the phone until a 2xx or a
     refusal, so one pressed off the tailnet goes with the next opening.
     The house sends WORD and SIGNIN only to a build numbered 202612292011
     or later.
   - `issue` and `row` stand beside `aps`, never inside it. A payload with
     another category, or without its key, is not shown while the app is
     open and leads nowhere when tapped. The title and body are shown as sent.
   - `badge` is optional and is the whole count, not one more: one for an
     unopened letter, plus one when anything is past its day. The app sets
     the same sum each time it has read Home, and when a letter is opened or
     a thing is done.
   - Wanted on `GET /v1/home`: `"date": "YYYY-MM-DD"` on the today row of
     kind "due", the day it falls. Without it the app calls the row past due
     only when its `sub` begins with "since".
O. The Mac wall (Prab, 2026-09-27 08:48, the study line, verbatim: "loving
   the app, by the way can we do a mac OS version so i can have the app as a
   full screen thing that always displays art, to dos and emails (for this we
   would need some kind of live refresh no?), and absolutely love the feature
   where i can click the art and it just displays full screen without any
   distractions, AMAZING chef's kiss, that is WONDERFUL"). Weights (BUTLER
   31): the painting alone on tap is the behaviour to keep; the Mac is a
   wall, not a second phone. The shape:
   - The destination. A Mac Catalyst destination on the Chintan target, not
     "Designed for iPad": yantar, the Mac on his desk that builds the app,
     is a 2018 MacBook Pro (Intel, macOS 15.8, Xcode 26.3), and iPhone
     apps run unchanged only on Apple silicon. Deployment iOS 17 maps to
     macOS 14; Catalyst keeps UIKit, SwiftUI and the notification names the
     app already uses. The phone's senses stay the phone's: HealthKit,
     CoreMotion, CoreLocation's significant change, BackgroundTasks, the
     MetricKit subscriber and the phone's own word go behind
     `#if !targetEnvironment(macCatalyst)` (or a protocol with a Mac no-op),
     and the Mac never posts to /v1/health, /v1/motion, /v1/location or
     /v1/phone. NetworkExtension's tailnet check reads the same on both.
   - The wall. Full screen (the window's toolbar hidden, `.windowStyle` or
     the Catalyst scene's fullscreen on launch, the menu bar away), the
     painting composed for a landscape frame: the house serves
     `GET /v1/paintings/ID.wall.jpg` since 2026-09-27 (1920 by 1080, the
     work whole at the frame's height, its own softened reflections on the
     open sides, the same mirrored ground the phone knows), cut on first
     ask and cached; the Mac asks for `.wall.jpg` where the phone asks for
     `.mirror.jpg`, and falls back to the phone's cut if the house says 404.
     The day's set, the tap to the painting alone (the chef's kiss, kept
     exactly), a swipe or arrow key through the set: all as on the phone.
   - The labels. On the wall, the way a museum letters a room: the date and
     the day's line at the head; the board's Today and This week as a
     narrow column at one side, done by a click (`POST /v1/done` as now);
     the Imbox as a second short column, sender and subject and when, from
     the new door `GET /v1/mail` ({"mail": [{id, who, subject, at}],
     "count"}; the house lists his Imbox from HEY, cached five minutes, the
     house's own cards left out; a label, never a to-do surface, BUTLER
     37). Text over the painting through the same glass and scrim; the
     column narrow enough that the work is still the room. A click on a
     mail line opens it in HEY in the browser (app.hey.com/topics/ID);
     nothing is sent or filed from the wall.
   - Live. His own word: "we would need some kind of live refresh no?"
     Yes: the Mac polls, no push. The board and the mail every 60 seconds
     while the window is on screen (both doors are cheap and cached), the
     painting record every ten minutes and at the day's turn (04:30 is
     when the house stocks the new set), the whole thing paused when the
     window is hidden or the Mac sleeps, resumed on wake. Nothing
     animates on a poll unless something changed; a new mail line fades in.
     ETag or a compare on the JSON keeps the wall still.
   - Shipping. Built and run on yantar itself: the sprint's runner builds
     the Catalyst destination, signs for development and leaves the .app in
     /Applications on yantar, opened full screen; TestFlight for Mac only
     if he wants it on another Mac (ASC is his hands). The phone build and
     its TestFlight lane untouched: one target, two destinations, the
     phone's screens and walk unchanged and re-seen after the split.
   The first slice: the destination compiling green on yantar with the
   senses guarded, Home full screen on the wall cut, the painting alone on
   tap; the columns and the poll the second slice; the mail column the
   third. First slice built (sprint 43): `see.sh --wall OUT` builds it ad
   hoc signed and photographs it, only when yantar has sat untouched ten
   minutes (the wall opens full screen over whatever is there, and the
   picture is the whole screen). Left of it, for the second slice: the
   lettering is phone-sized on a laptop (the date and the label small at
   the corners; the wall wants a size of its own and wider margins, laid
   out with the columns), the house address typed on the Mac (an ad hoc
   build has no Keychain; the look passes `--house`; a development signed
   build in /Applications is the Shipping item), and the first launch's
   crash seen once (a segfault, no report, not seen again in three).
   The house's steer, 12:36 (his word first): the wall turns through the
   day's set on its own, a Mac setting of 5, 15, 30 or 60 minutes, 15 by
   default; each turn a slow classic crossfade, two to three seconds,
   nothing sliding; the label (title, artist, year, credit) stays bottom
   right with the painting alone, small over a short shade; the phone
   untouched. Built (sprint 44): the Wall menu in the menu bar (Turn Every,
   `wall.minutes` in UserDefaults), a turn by hand starting the wait again;
   the crossfade 2.6 s with the old picture whole under the new one (the
   Mac's Painting and Gallery.under); ContentView's WallLabel. The eyes:
   `--turn S` paces the wall in seconds; wall.sh times the full screen turn
   and waits for it, and calls a photograph CONFIRMED only when the wall
   itself says (`--say-window`, Caches/wall-state) its window is full
   screen, in front and on the space in view. The runner's session sees no
   windows (System Events and the window server's list both came back
   empty over a full screen wall), so the wall says it. Left of the steer:
   a CONFIRMED look with the full screen time measured, and a frame inside
   the crossfade (sprint 44's ledger). Next: the columns
   (the board, then `GET /v1/mail`), the 60 s poll, the wall's own lettering size.
   His word on the first build (2026-09-27 12:36, verbatim: "it is
   fantastic chintan, any way on the mac app we can change art every 5
   minutes, maybe we can add this as a setting where i can switch between
   5, 15, 30, 60 minutes. absolutely love that i can have art that
   transitions (classic but slow fade in and out is fine, make it slow
   though) and one last thing is even in full screen no distractions we
   should keep the title and info on the bottom right if that makes
   sense"). So, ahead of the columns: (a) the wall turns through the day's
   set on its own, a setting on the Mac of 5, 15, 30 or 60 minutes
   (default 15), kept in the app's defaults; (b) every turn a slow
   crossfade, classic, two to three seconds, the old work dimming out as
   the new one comes up, nothing sliding; (c) the label (title, artist,
   year, the museum's credit) stays at the bottom right of the wall even
   with the painting alone, small, in the museum's lettering, over a
   short shade so it reads on any work; the phone's alone view is
   untouched. The Mac only; the phone keeps its tap.
   And at 13:14 (verbatim: "i actually LOVE it it's freaking amazing, but
   can we not have the info of art on the bottom right stay consistent, as
   in literally stay the same when i click to view art full screen, and by
   the way there is a debug version that seems like the more ahead version
   that should be the one that opens when i open chintan which is in the
   application folder but isn't for some reason ... given the macbook pro
   aspect ratio we could widen the pool on chintan no? like it's all
   portrait ratio"). So: (d) the label at the bottom right does not move,
   resize, fade or reflow when the painting goes alone or comes back: the
   same view in the same place, only the rest of the wall leaves; (e) every
   green build now replaces /Applications/Chintan.app (wall.sh), so the app
   he opens is the newest; (f) the house stocks a second shelf for wide
   frames, landscape works chosen for a 16:9 wall (the same museums, the
   same subcontinent third, cut with the mirrored ground above and below
   when the work is squarer than the frame), served at
   `GET /v1/paintings?frame=wall` with each picture at
   `/v1/paintings/ID.wall.jpg`; the Mac asks for that shelf and falls back
   to the phone's shelf when the house has no wide set yet. The phone's
   shelf and its portrait pool are untouched.
   Done (sprint 45): (d) one WallLabel over the wall and the painting alone
   alike, Home's foot keeping its room unseen; (e) kept; (f) the Mac asks
   `?frame=wall` first. Left: a CONFIRMED look (the wall now says its
   window state on stdout, `open --stdout`, not yet seen working), a frame
   inside the crossfade, then the columns.
   The house's steer, 17:41 and 18:05 (his word: "run the full collection
   on the Mac as well, why not"; three letterings, "one without, one with
   smaller titles and basic info, one with detailed info"). Built (sprint
   46): every turn asks `GET /v1/wall/next` and hangs that work; the last
   six stay (Caches/paintings/hung.json) for a swipe back and the next
   open; the wide shelf only when the house is silent; the label follows
   the record's `label` word (off, basic, detailed; `--letters WORD` for
   the eyes). Left: the first look at it (never opened: at 18:12 every open
   failed at spawn, launchd 162, and after that yantar was in use), then
   what sprint 45 left.
   The crash and the click round (Prab, 18:18). Done (sprint 47): the
   crash was the eyes' own re-sign (the ledger), mended and seen; a click
   on the art steps wall, bare, basic, detailed, wall, the house's word the
   opening step; the lettering at the Linux wall's scale. All seen
   CONFIRMED, so the open loop, the three letterings and a turn inside
   the house's loop are seen too. Left: a frame inside the crossfade,
   then the columns (the board, then `GET /v1/mail`) and the 60 s poll.
   The board column and the poll built (sprint 57): WallBoard (ContentView)
   letters Today and each day left in the week at the wall's top right,
   nine things at most, the rest "and N more this week"; the day's things
   leave the foot on the Mac; Home reads the board and titles every 60 s
   while the scene is active (`--poll S` for the eyes, each read said as
   `wall-poll same|changed|unheard`), taking only a changed board. wall.sh
   gains `column` (`--open day`, an invented week). Left: the column SEEN
   (yantar's display could not be photographed in sprint 57; nothing
   installed), then done by a click (`POST /v1/done`), then the mail column.
   The column SEEN (sprint 58) by the wall's own drawing: on SIGUSR1 it
   draws its window and says it on stdout ("wall-photo", base64 JPEG);
   wall.sh takes one beside every photograph as NAME-self.jpg, said SELF,
   never CONFIRMED, never counted toward installing. Its shade deepened so
   a pale work no longer greys the first words. The label's shade deepened
   the same way (sprint 59: held dark past its first words, wider for the
   detailed card; wall.sh gains `label`, the detailed card with the
   painting alone). Next: done by a click (`POST /v1/done`), then the mail
   column.
   Done by a click built (sprint 77): a click on a thing in the column
   opens a gilt Done under it, as the phone's leaf does; a click on Done
   posts `/v1/done` with the line as the house printed it, the circle
   turning while asked, and the thing fades from the column once the house
   has it (kept gone through the minute's reads); a house without the door,
   or one that does not answer, gets a plain line under it. The column's
   shade takes no clicks, so a click on the art still steps the letterings.
   wall.sh gains `column-done` (`--wall-open N`, the Nth thing opened). Seen
   SELF only (yantar's display still cannot be photographed). Left: a click
   seen lifting a real thing off (never in the eyes, since it would mark
   his board), then the mail column (`GET /v1/mail`).
   The mail column built (sprint 79): under the week, past a short gilt
   hairline, "Imbox" lettered as a day's name is, then four letters at most,
   each the sender small with when in gilt (the hour today, yesterday, the
   day's name in the week, then the date) and the subject under it in the
   serif, two lines at most; "and N more in the Imbox" from `count`. The week
   gives up two things (seven, not nine) while the Imbox stands under it. Read
   at the open and with the board every minute, taken only when it changed,
   so a new letter fades in; a 404 takes the column away, a silent house
   leaves it standing. A click on a letter opens app.hey.com/topics/ID.
   `--open day` letters an invented Imbox under the invented week (wall.sh's
   `column`), and each poll says `mail none|same|changed`. Seen SELF, against
   the real house's door as well. Left: a click seen opening a letter in the
   browser (never in the eyes, it would open his mail on the desk), and the
   CONFIRMED look the display has not yet allowed.

P. The house draws (Prab, 2026-09-27 12:07, the study line, verbatim: "if we
   decouple the skeleton from the UI (including the background), we can push
   changes much faster or is that just a fantasy?"; and, the same message,
   the weight: "I noticed haptic feedback and that was amazing this morning,
   really coming together", "I love our iphone app"). Not a fantasy, but a
   line to draw carefully. The app today is already half decoupled: the
   painting, the day's line, the board's text, the mail, the visitors and
   the voices all come from the house at run time, so most of what he sees
   changes without a build. What still needs a build is how it is drawn:
   the layout of a screen, the type, the gestures, the haptics, the
   animation. The three roads:
   - A web view in a shell: the fastest to push and the wrong one. The
     things he named as the app's joy (the painting alone on tap, the
     haptics, the swipe through the set, the offline shelf, the senses)
     are native; a web view would trade them for speed and the app would
     feel like a site. Never this.
   - Server-driven layout: the app ships a vocabulary of native pieces
     (a label in small capitals, a serif title, a leaf of lines with a
     gilt date, a column, a plaque, a painting layer, a ring, a mail
     line) and the house serves each screen as a tree of those pieces
     with their data (`GET /v1/screens/home`, `/board`, `/wall`), plus
     the look as tokens (`GET /v1/look`: the palette, the type scale, the
     spacing, the scrim strengths, which tabs exist and in what order).
     A change in what shows, where, how big, in what order, on which
     screen, ships the moment the house's JSON changes; the phone and the
     Mac wall read the same trees, so one edit dresses both. A new kind
     of piece, a new gesture, a new animation still needs a build, and
     those are the rarer changes. This is the road: Airbnb's and Lyft's
     apps work this way; Apple allows it, since it is content and layout,
     never code.
   - The build cycle itself made cheaper: the sprint already builds and
     ships to TestFlight in about an hour, most of it Apple's processing
     and the install; the Mac wall on yantar needs no TestFlight at all,
     so a Mac change is minutes.
   The shape, in slices after the Mac wall: (1) `/v1/look` on the house,
   the app's Theme reading it at launch and on every refresh with the
   shipped values as the fallback, so a colour, a type size or a scrim can
   change from the house; (2) the Home screen as a tree from
   `/v1/screens/home` rendered by a native vocabulary, the shipped Home
   kept as the fallback when the house is away; (3) the Board and the
   wall's columns the same way; (4) the vocabulary grown as the house
   asks for pieces that do not exist yet, each one a build, the last build
   of its kind. Everything that gives the app its feel stays in Swift:
   the painting layer and its alone view, the gestures, the haptics, the
   senses. The rule: the house decides what and where, the app decides
   how it feels.
   Slice (1), the app side, built (sprint 80): Look (Theme.swift) reads
   `GET /v1/look` with Home's every refresh, keeps it in Caches/look.json so
   it opens with the app, and Theme draws each of its values through it, the
   shipped value wherever the house says nothing; a 404 returns the phone to
   the shipped look, a quiet house leaves the kept one. The shape it reads:
   {"palette": {"ground", "plaque", "ink", "gilt", "saffron", "bone",
   "lampBlack", "giltOnArt": "#RRGGBB" or {"light": "#RRGGBB", "dark":
   "#RRGGBB"}}, "spacing": 16, "foot": 96}, every key optional, a colour
   only taken when both its modes read. `see.sh OUT board@look` draws a tab
   in the look at /tmp/see/look.json (or CHINTAN_LOOK). Left of (1): the
   house's door itself, then the type scale and the scrims as tokens (Theme
   has no scrim value yet; each screen draws its own). Held (the reviewer's
   fix, 2026-10-11): nothing deeper in P until the door answers and a real
   look is photographed on the phone; EVIDENCE.txt says the door's answer on
   every look (404 on 2026-10-18 and 2026-10-22). The one sprint the steer
   allowed while it waits, a held leaf answering with a plaque, is done
   (sprint 85, the Board's things). Next, once the door answers: the real
   look photographed, then slice (2), Home as a tree.
Q. The widget (Prab, 2026-09-27 19:26, verbatim: "i like this so much that
   i want it as a widget on the iphone. you would need to figure out how to
   display it in different aspect ratios because i know widgets have certain
   ratios. i think i will put it as the biggest sized widget on my home
   screen and i have an iphone 15 ... pro"). The house composes: `GET
   /v1/wall/next?frame=large|medium|small` gives one fresh work off the
   walls' own loop, its picture at `/v1/paintings/ID.FRAME.jpg`, cut at the
   15 Pro's 3x sizes, the rest whole in the mirrored ground. Built (sprint
   48): the ChintanWidget extension (ChintanWidget/, embedded on the phone
   only, never on the Mac), large, medium and small from one view; the
   picture edge to edge as the container's background; the label bottom
   right over a short shade as the house's word says (off, basic, detailed;
   the small square the title alone); a refresh asked every 15 minutes and
   on every opening of the app; the last work of each frame kept in the
   widget's own Application Support, so off the tailnet the widget keeps its
   picture. No App Group (sprint 50: the profiles carry none and the key may
   not register one, so run 36385134219's archive failed): the house address
   is one constant, House.swift in both targets, read from the Info.plist
   key ChintanHouse that ship.sh, see.sh and widget.sh fill from
   CHINTAN_HOUSE at build time, so it never enters the repository; the app
   uses it too when nothing is typed in settings. A tap opens chintan://painting/ID: Home, the painting
   alone, that work if the phone holds it, else Home's own. The eyes:
   `see.sh --widget OUT` (widget.sh, ChintanWidgetEyes) opens the home
   screen's gallery and photographs each size, then places the large one.
   Sprint 49: (b) seen, the small square letters the title alone. (a) is
   a wall in the simulator, not a page: every "Add Widget" tap since sprint
   48 faulted SpringBoard (EXC_BAD_ACCESS in -[SBHRippleSimulation clear],
   its drop ripple; SpringBoard-*.ips in ~/Library/Logs/DiagnosticReports),
   with room on the page and with Reduce Motion on alike, so nothing was
   ever placed. The eyes now carry the preview out by a press and drag
   instead (no fault, but the drag closed the gallery with nothing placed;
   try a longer hold before moving, or a slower drag, once), photograph
   `placed-edit`, walk the pages to the widget, and find it as the home
   screen names it (an icon, identifier chintan, value "Widget"). Left:
   (a) placed by the drag, or else seen only on his phone; (c) seen on
   his phone after the next TestFlight build, whose archive signs a second
   bundle, Prabhchintan.Chintan.Widget, with no capabilities, which cloud
   signing registers by itself. Never register App Groups by API.

- **Bugs, seen in sprint 65 at the largest text: mended (sprint 74).** (a)
  Home's label held hangs from the head, the two names away while it is
  held, its type stopped at the first accessibility size. (b) The Study's
  name held stands whole above the composer: its type stopped there too and
  its lines bounded, so no scroll was needed and the word for the house
  stays under the thumb's slide. (c) The names' strip dissolves over its
  last 44 points before the gear.

- **The feed, what is left after sprint 66.** Built: the pane, its cards,
  the three marks, the fold, the Kept face, the cache and the queue,
  (sprint 65) pictures on cards and the painting card, and (sprint 66) the
  walk, the hitch walk and the audit all reach the pane; the walk's swipe
  is real and folds on the phone alone (`--feed-staged`). Sprint 67: the
  soft ground is a small cut softened once (no change in the numbers by
  itself), the copy and first pictures are warmed while Home rests, and a
  card's time is read once; feed open 86.5 to 75.9 ms/s. Left: one frame
  of about 120 to 250 ms as UIKit's sheet transition builds the List's
  first cells (sampled with `see.sh --hitches --sample --at S`, the
  meter's own walk now opens the pane too, "feed open, no hand" 61.5).
  Next: try the pane's first cells lighter (FeedText's hidden twin and
  mask, the painting card's material) or the rows let in after the rise,
  and read a Release build's frames, since Debug's first-use type lookups
  show in the sample. Study scroll is one dropped frame per swipe of the
  test hand (none on the board), 4.7 to 9.4 across runs with nothing in
  the Study changed. A mark made offline and sent when the house answers
  is still unseen.

- **The feed from anywhere, what is left after sprint 68.** Built: read on
  every opening, foreground and pull; the road when the house is away; marks
  by the way the feed last came. (a) The stale line wrapping and lowering
  the first card: mended (sprint 71), one line, "house quiet since" and the
  hour, or the date on another day. Left: (b) A dismiss made while away was not posted by the eyes (the walk's fold
  stays on the phone, so no real row leaves his feed); it takes the same
  queue and road as the like, which was seen heard. (c) A mark queued with
  both the house and the road out of reach, then sent, is unseen.

- **hawa's six-times replay: cleared (sprint 69).** One word said to hawa,
  the app left and brought back three times, counted at a stand-in house:
  one POST /v1/say, polls on its own id until the reply, and nothing after,
  whatever the returns. `resume` only asks after a word (GET), and the pager
  builds the Study once, so the launch word's `.task` never fires again.
  The copies were the eyes' toast word, said to the real hawa on every
  look; `study@hawa` now speaks only to `scripts/standin.py` on the Mac and
  writes how many words reached it (NAME.count, 1 is right).

- **Feed open, after the read waits (sprint 70, median of three).** The
  fresh read now waits for the sheet's own transition to finish and a card
  to be drawn, and a read begun as the app came to the front waits too; it
  moved nothing: 99.8 ms/s (97.1 in sprint 69), no hand 91.3 (86.5). So the
  read was never the cost. A sample across the no-hand opening shows the
  card bodies at a few percent and the rest UIKit's collection view laying
  out the sheet's first cells. Sprint 71 read a Release build (`see.sh
  --hitches --release OUT 3`): feed open 101.4, no hand 89.7, the same as
  Debug, so Debug's first-use costs were never it either. The phone's own
  MetricKit cannot be read from yantar (it only posts to the house); the
  door wanted is below. Release also shows "tabs, no hand" at 111.1 ms/s,
  one stall of about 730 ms on the first turn, worth a sample before the
  cells. Sprint 72 made the cells lighter (the mask a wash of the plaque's
  colour, the painting card and a coming picture on a flat smoke): feed open
  110.5 to 108.7, no hand 105.2 to 103.5, flat. The twin held back until the
  pane had risen was tried and made it worse (130.1, no hand 124.5): the
  cards drawn again as the rise ends land inside the opening; reverted. So
  the cell bodies are not the cost either; the rest is UIKit's sheet and
  collection view. Closed (sprint 73, the house's steer): the feed's rise is
  no longer measured. The phone has posted no hitch metric in fourteen days,
  so a `GET /v1/metrics/last` door would stay empty; it is not wanted. Open
  it again only when the house has a payload from the phone in hand. The
  Study's own-word bubbles and composer: done (sprint 73). Opened again on
  the reviewer's fix (sprint 86): the pane is now a UIKit sheet over a
  hosting controller made once and laid out while Home rests (`FeedDoor`),
  and the open fell from 110 to about 60 ms/s, with no hand 109 to 58. The
  samples taught three things: a hosting view with no window draws nothing,
  so the pass hangs it in the window under the screen's foot and takes it
  down again; the sheet's own safe area laid the pane out again inside the
  rise, so the pane reads none (`safeAreaRegions = []`) and carries the
  home bar's room at its foot; and left hung, the pane made every other
  gesture heavier (study scroll 3 to 37). Left: one frame of about 130 ms
  as the sheet re-adds the pane, and one of about 60 ms about a second
  later as the house's fresh rows land. Next: sample the 130 (the sheet's
  shadow image and the pane's re-render on re-adding were both in the
  stacks), and let the fresh rows in without a re-layout of the cards above.

- **The feed's rows, shaped by the house (sprint 73).** The app now drops a
  card's body when it is only an address, a feed's own lettering around one
  (fewer than six words once the addresses, labels and numbers are out, the
  shape "Link: https://... Points: 12"), or the title said again; a title
  that is only an address gives way to the text. That is the app's
  tolerance, not the cure: the house should shape news and X rows itself so
  `text` is a sentence of what the thing says, or empty. A Reddit row's body
  still opens on its own lettering ("r/name, /u/name. Title.") before the
  post; the house should cut that too.


- **The plain field, for the house to trim (asked in sprint 75).** A work
  photographed on a plain studio field (grey or white seamless around a
  panel with a broken edge, as an ancient painted panel often is) reaches
  the phone with the field kept, so the work floats small in grey inside the
  mirror. The house's trim before composing (K) should treat an even field
  the way it treats a black line or a mount: find the work's own bounds
  where the field's colour stops being near-flat, cut to them, then compose
  at the frame's width. The app needs nothing new; the picture's path keys
  on `fit`, so a recut work should come with a new fit word (say
  "mirror2") so the phone and its caches take the new cut.
  Sprint 76 built a side trim on the phone; the reviewer turned it off
  (sprint 77: it cut into today's scroll and halved the two seals the
  house's picture shows whole). Border trimming is the house's alone: the
  plain field all round, a side mount, and a top or foot border on a work
  as tall as the frame, each with a new fit word. Do not trim on the phone.

- **Board's leaves and shelf names: done (sprint 75).** 12 point corners as
  the Study; a shelf's name stands only once its first leaf is 36 points
  clear of the foot's fade. Its scroll cost mended (sprint 76): board scroll
  34.5 to 12.5 ms/s. Left: about 12.6 with no reveal at all on today's board,
  above the bar of 10 and above sprint 72's 6.3; not the reveal. Next for
  it: a sample across the board scroll (`see.sh --hitches --sample --at S`).

- **A thing done leaves the phone with the house's list: done (sprint 87,
  the house's steer of 2026-10-23).** The Board reads `/v1/board` again on
  every return to the front, every turn onto its page, and once more after
  a done is taken, and moves only the rows that left or came (a thing keeps
  its id across reads, matched by its line). `see.sh OUT board@back` proves
  it at the stand-in (NAME.reads, 3 is right). Left, unseen: whether Home's
  things follow a done made on the Board before Home's own next read.

- **Your word, the faisla shelf: built (sprint 88, his steer of
  2026-11-08).** On the Board above Today, only while `GET /v1/faisla` has
  items: the first card whole (Faisla.swift), the next ones as edges under
  it. A yes or no is two plaques, a choice a column closing on None of these
  (added by the phone when the house leaves it off), an opinion a field with
  the keyboard's mic and a Give it plaque. A comment under every card grows
  when touched. A plaque posts `/v1/faisla/answer`, the card folds and the
  next rises. A refusal leaves the card and says the door's own text. A long
  question stands at four lines, whole on tap. `see.sh OUT
  board@faisla-0|1|3|chon|raay|answer|refused` draws each from the
  stand-in's invented queue. Left, in order: (a) the voice batch (long press
  on the shelf's name, `/v1/faisla/batch` and `/confirm`, the mapping as a
  checklist), the next sprint by his word; (b) the house's lean runs four
  italic lines on a real card, so cut it at two, whole on tap, as the
  question is; (c) a decided card re-opened from the day's done shelf
  within the hour, which needs the door to take a second answer on an id
  (today it answers 422); (d) the eyes: after the first stand-in look in a
  run, later ones draw on lamp black, not the painting, so put a real board
  look first in each mode; (e) the audit's four open findings, all the file
  tile's caption in the evidence strip ("partially unsupported" dynamic
  type, light and dark, resting and with a leaf open): the caption grows
  but the tile is a fixed 64 points. Let the tile grow with the text, or
  letter the caption under the tile, not inside it.

## The ledger (newest first)

- 2027-01-01 · the phone watches the house's named places (the house's steer,
  his yes of the day; the senses, slice 4b). 5556cc3. Told always, the phone
  reads `GET /v1/places` (on launch, on opening, and when a location answer
  carries another tag), hands the circles to iOS, and posts "enter" or "exit"
  with the place's id as he crosses one, the app open or behind another. One
  the house did not hear waits with the visits, oldest first, twenty at most;
  a crossing the house refuses (4xx) is let go. While Using, or Stop telling,
  lets every circle go. Settings, Where you are: "It is also watching 3
  places the house named, and tells it as you come and go."
  The API: the target is iOS 17.0, so CLMonitor, no fallback needed. Two
  things learned: a hyphen in the monitor's name ends the app at launch, so
  it is "HousePlaces"; and from iOS 18 its events reach an app not in use
  only while a CLServiceSession for Always is held, so one is, taken only
  once Always is already given.
  Proved by `see.sh --places OUT` (new, places.sh; `--built` reuses the last
  build) against the stand-in with invented circles: ten unit tests on the
  pure parts (Places.swift) and fifteen checks in the simulator, all PASS: in
  front, behind another app, the house deaf and then told in order, a
  changed tag, a fresh launch, an empty list, While Using. Two bodies as
  heard: {"lat":10.5,"lon":20.25,"acc":5,"at":"2027-01-01T22:58:42Z",
  "kind":"enter","name":"the-museum"} and {"lat":10.55,"lon":20.25,"acc":5,
  "at":"2027-01-01T22:58:44Z","kind":"exit","name":"the-museum"}.
  Seen: settings@watching, @watching-1 and @watching+large, light and dark.
  The walk: 61 of 61 PASS. The audit lists 92 findings; the walk never opens
  the room with the new line on, so that line was judged from the plates, not
  by the audit. The Mac wall still builds (built only, not looked at).
  Not proven: a real phone, a crossing that wakes an app the system had
  ended, and how soon iOS says it outside the simulator. Stop telling letting
  the circles go was read in the code, not pressed.
  For the house to check: before the script proved whom it talked to, two
  test launches between 17:50 and 17:56 Eastern never reached the stand-in,
  most likely sent to an address an older look had left in the simulator's
  Keychain (saving the stand-in's over it mended it). Which house
  that was could not be read afterwards. If a fix near 10.5, 20.25 was heard
  then, it is the simulator's: drop it. The script now saves the stand-in's
  address first and wakes no sense until the stand-in has heard the app.
  For his word: the room's note still says the phone "keeps nothing but the
  word". It now keeps the list's tag, the count and the ids of the places he
  is inside (so nothing is told twice), and iOS holds the circles; the steer
  allowed one new line only, so the note was left.
  Also for the house: each look's build.log carries the house's address, and
  /tmp/see/last is kept as an artifact of a public repository, so this last
  look leaves the log out; a look copied whole with cp -r would carry it.
  No new door.
  Funnel: nothing

- 2026-12-27 · notifications, the app side (the house's steer, his yes of the
  day; chunk F). ed7b091 and the commit carrying this line. The first time he
  comes home from a letter the phone asks, once, whether chintan may notify
  him; never on a first frame. After that two kinds only: a letter's notice
  opens the issue it names, coming down under a line that says it is on its
  way when the phone lacks it; a thing's notice opens that thing on a small
  sheet of the letter's paper, when it falls, its reasons, Done and Not yet,
  and says so when it is no longer on the board. Done is on the notice too
  and never opens the app; one the house did not hear waits on the phone. The
  icon's badge counts an unopened letter and a thing past its day. Settings
  has one line, On or Off, and the way to change it. The Board page left the
  phone on 12-25, so the sheet is the row's own place; the TODAY row on Home
  still opens nothing.
  Seen: thing, thing@late, thing@gone, settings, light and dark, and
  thing@late+large; the walk sends real payloads with simctl push and takes
  both kinds, the ask, the badge and Done with the app away, every check
  PASS on the last three runs. One run before them failed: a tapped notice
  brought the app forward and the letter's masthead never stood. Mended in
  the letter's arrival (one overtaken by another issue now moves nothing and
  marks nothing read); that cause was read from the code, not caught in a
  picture, so a FAIL there again is the first thing to look at.
  The simulator was given a token by Apple and told it once, as
  sandbox. The audit's findings on the new sheet are the two families it
  already gives every screen (type "partially unsupported", though the large
  plate grows; Home's words behind the sheet).
  Not proven here: cloud signing with the new entitlement (aps-environment,
  development in Debug, production in Release). This run built Debug
  only and could not archive, so the ship's own signing is the first word on
  it; Xcode has to add Push Notifications to the app's identifier by itself,
  and if the archive stops there, that box is ticked once by hand at
  developer.apple.com. Nor a push from Apple's own servers, a true
  lock screen, or a Done that wakes an app the system had ended.
  Doors needed: `POST /v1/push/token` and the sender, the whole contract
  under F; and `date` on the today row of `/v1/home`.
  Funnel: nothing

- 2026-11-29 · the widget follows the typed address (the house's steer, one
  fix only). 737b882: the address typed in Settings is saved into a
  Keychain group both the app and the widget hold (keychain-access-groups,
  `$(AppIdentifierPrefix)Prabhchintan.Chintan.shared`, on both targets;
  the app keeps its own app id group first so the road stays where it was),
  readable after the first unlock so a refresh on a locked phone finds it.
  An address saved before the group is read and saved again inside it on
  launch, so it is never typed twice. The widget compiles KeychainHelper
  and asks Keychain.loadHouseAddress() (typed, else House.address) for the
  wall, the image and the glance; Save in Settings reloads every widget
  timeline. A build signed with no team saves outside the group, as before.
  Eyes: `see.sh --widget --typed` letters a refusing address into the build
  and saves the real one as if typed (`--typed` launch argument). Seen
  (/tmp/see/3, /tmp/see/4): the gallery hangs works at every size from a
  build whose own address refuses. Not proven by the stills: the gallery
  snapshot shows a kept work first, and this run could not reach the
  simulator's widget container to clear it, so a fresh fetch and a kept
  one look the same, and in the final look (/tmp/see/last) the house did
  not answer this Mac at its address at all (the look door said URLError,
  Home said the house is not answering), so those gallery works were
  almost surely kept ones; and cloud signing for the device was not run here, so
  the ship's own signing is the first word on the new entitlement. No new
  door.
  Funnel: nothing

- 2026-11-25 · a like on the work itself (the house's steer, his yes of the
  day). d26d49f: on the painting alone a double tap likes the work, `POST
  /v1/mark {"surface": "painting", "thing": the shelf's id, "mark": "more",
  "on": true, "title"}` (Marks.tell, told at once and held on the phone only
  once heard), and on a work already liked takes it back (`"on": false`). A
  gilt line rises in the foot where the kept line stands, "More like this" or
  "Taken back", gone after 3.5 s; a house that does not answer says so in
  saffron and nothing is held. The single tap is not slowed: it brings the
  day back at once, and a tap within 0.35 s after it, while the day fades in,
  is the like, so a double tap likes the work and lets the day return under
  the line (a long press stays Keep). VoiceOver: "More like this" or "Take
  back the like" beside Keep, and "Liked" in the painting's value. Seen:
  jharokha@alone-liked, @alone-unliked, @alone-like-away, light and dark
  (the painting alone draws the same in both). Not yet seen: a real double
  tap filmed by the walk, and the line over the day returning. 61f98e6: with
  this change the Mac wall's ContentView body no longer type-checked in time
  (Debug, x86_64), so the body is read in three parts (pages, hung, body);
  the wall draws again (/tmp/see/9/wall). The walk's tests still reach for
  the unhung Study tab and fail there, an older break than this sprint.
  No new door.
  Funnel: nothing

- 2026-11-21, the afternoon · by hand from the study (his words 12:55 and
  13:01). The letter redrawn as one sheet (Iowan Old Style, a masthead, gilt
  ornaments, nothing boxed), then a size finer. His marks: Marks.swift, a
  quiet row (more, less, keep, a pencil for his own words) under each piece
  of the letter and under Home's line opened whole, told to `POST /v1/mark`
  and held on the phone; a mark unheard waits. The large widget letters the
  Imbox at the head's other end; a second widget, The day (medium), hangs a
  work with his day in three lines; both read `GET /v1/glance`. Seen:
  jharokha@letter, @letter-2, @line, and the widget gallery (large with
  Imbox clear, the day). Not yet seen: the Imbox with mail in it, the pencil's
  field open, the accessibility sizes. screens.yml takes `widget=true`.

- 2026-11-21 · by hand from the study (his word 12:10, 'build it now'): the
  morning letter hung in the app. Letter.swift (the issue as the house's
  pieces from `GET /v1/letter`, else the feed's road at the worker's
  /chintan/letter, else the phone's kept copy), opened from a third mount at
  Home's head (`--open letter`), a gilt point for an issue not yet opened.
  The tap ledger gains `letter`, `letter.piece` (ISSUE|PIECE with seconds on
  the screen) and `letter.link`. Seen: jharokha and jharokha@letter, light
  and dark, the three mounts fit one row. Not yet seen: the lower pieces
  scrolled, and the accessibility sizes with three mounts.

- 2026-11-20 · the ground up (chintan, by hand, on his word of 17:36 and
  17:42 the same evening: the raised line was meaningless to him, "I don't
  think I'm the end user for it"; think the app from the ground up, an arm of
  the portrait and the teachers; drop the chat). Read first: 508 visits in a
  month at a median of three seconds, 34 marks on 6,350 feed rows, no word
  from the chat since 09-22. So five rules now govern every screen: three
  seconds pays; he is the subject, never the operator; one thing in one
  place; the house learns by watching and never asks him to rate what it can
  see; nothing served daily goes stale. Built: the Study tab gave its page to
  the Mirror (Mirror.swift: his days as sentences with a line over thirty
  days, the day's lesson whole with three marks, the day's teacher; Settings
  hangs from its head now). Home carries one line under the day's things,
  whose it is lettered over it, the whole of it on a tap (`--open line`). The
  mark beside the rings is his: gold while nothing waits on him, saffron for a
  decision or a thing past its day, never the house's upkeep (`--open yours`).
  The feed opens on the day's few, the rest one tap under them. The tap ledger
  (Taps, POST /v1/taps) notes what he opens and for how long and goes as the
  app leaves the front; the house's eyes and the walk leave none. The widget
  letters the line at its head on the larger frames (compiled, not yet seen).
  The feed's door is named to every rising (the dead tap of that afternoon).
  StudyView.swift and ConversationStore.swift stay in the tree unhung for one
  release, his to call back. LEFT: the walk (ChintanWalk) still walks the
  Study and will fail there until it is turned to the Mirror; see.sh's study@
  looks are dead; the widget's look unseen. The house side: mirror.py,
  taps.py, feed.py few() in the chintan repo.

- 2026-11-08 · sprint 88 (60aec4f and the commit carrying this line): his
  steer, the faisla shelf, three looks of three. Before this, a decision the
  house drew up reached him only off the phone. Now the Board opens with
  Your word above Today while any wait. One card stands at a time in the
  museum look: when it is due in gilt capitals, the title in the serif, the
  question, the house's lean in gilt italic, what happens if left, the
  evidence as small framed thumbnails that open full screen, then the answer
  by its shape, then a small comment line. The cards after it show as two
  edges under it, so how many wait is seen and not counted. A press sends
  the answer with the comment, gives a success tap, and the card folds as
  the next rises. A door that refuses leaves the card and says its own
  reason in saffron. First look (/tmp/see/1): every shape drawn right, but
  the heading's shade greyed the card's head in light, and the stand-in
  looks after the first lost the painting. The shelf now stands over that
  shade, and a real board look goes first (/tmp/see/2). The live queue's
  first card had a question a paragraph long that pushed the plaques off
  the screen. It now stands at four lines, whole on tap (/tmp/see/3, the
  final look). Seen with 0, 1 and 3 waiting in light and dark, a choice, an
  opinion, an answer taken and a refusal. The Board below is unchanged.
  The evidence pass (/tmp/see/3; the sandbox refused the copy to
  /tmp/see/last again): look door 404, the wall unchanged. Hitch lines
  (ms/s): reveal 30.0, feed open 72.0, feed scroll 36.6, first visits 37.6,
  tabs 55.4, swipe 89.8, board scroll 21.0, study scroll 3.0; no hand: rest
  0.0, tabs 137.4 (worst 753 ms, the first-turn stall already named),
  neighbours 30.5, feed open 54.2, board scroll 0.0. The board scroll and
  swipe ran higher than sprint 87 (7.0 and 39.3), with a taller card now at
  the head of the Board, so read them again before calling it a cost. The
  audit read 6 findings, all new on the shelf. Mended after that look, in
  the second commit: the comment line now takes a touch 44 points tall (the
  field's own frame stays one line, waived by name in ChintanWalk), and the
  file tile is one element. Four stand open, (e) above (/tmp/see/a5).
  Door wanted from the house: none new; the four live doors are what the
  shelf reads, and (c) above wants the answer door to take a second answer
  within the hour. Funnel: a short card that asks one clear question with
  two or three large answers, and folds away once answered, would suit a
  pin or a day that needs a yes or no from its owner.

- 2026-10-23 · sprint 87 (447a354, 37cc5b5 and the commit carrying this
  line): the house's steer, three looks of three. Before this, a thing done
  elsewhere stayed on the Board until a pull. Now the Board reads the house
  again each time the app comes back to the front, each time its page is
  turned to, and once right after a done is taken. The rows that stayed keep
  their ids, so only a thing that left lifts off its leaf and a thing that
  came fades in. Nothing else flashes, and an open thing stays open. A read
  asked for while another runs wins, so a stale read never brings a done
  thing back. The eyes' stand-in now keeps an invented board, and `see.sh OUT
  board@back` drops a thing at the house while the app is put away. First
  look (/tmp/see/1): four things before, three after the return with no
  pull, and the returning frame caught the row mid-lift. The launch read
  twice, so the scene's first turn to active is now left to the first read
  (/tmp/see/2: 3 reads, Home's and the Board's at launch and the Board's on
  return). The wall's Mac build refused a name clash with Home's and was
  mended (37cc5b5). Final look /tmp/see/4 (the sandbox refused the copy to
  /tmp/see/last again), by the evidence pass, with
  board@back in both modes: look door 404, audit 0 findings and 142 waived,
  the wall built and drew nothing new. Hitch lines (ms/s): reveal 47.2, feed
  open 67.5, feed scroll 34.1, first visits 26.0, tabs 36.5, swipe 39.3,
  board scroll 7.0, study scroll 4.6; no hand: rest 0.0, tabs 140.8 (worst
  765 ms, the first-turn stall already named), neighbours 36.6, feed open
  83.2, board scroll 0.0. Funnel: a list that drops a thing the moment it is
  finished anywhere, with no pull, so it never shows what is already done.

- 2026-10-22 · sprint 85 (58e5281 and the commit carrying this line): the
  reviewer's fix, as the house steered, three looks of three. The look door is
  still 404, so this sprint did no polish and left chunk P alone. It did the
  one thing the steer allowed: a held leaf now answers with a plaque. A thing
  on the Board answered only to a tap; pressed and held, it now grows the
  plaque Home's things grow, the leaf's width, standing just above it and
  rising from its foot (`.snappy`, a soft impact). The plaque carries the day
  in gilt words ("Tomorrow, Friday, October 23"), the thing in the serif, and
  the whole of its why. The thing held turns gilt. Let go and it folds. First
  look (/tmp/see/1) had the leaf's own gilt edge drawn across the plaque where
  it rose over the leaf's earlier rows. The leaf's fill and hairline now stand
  under its rows, so nothing crosses it (/tmp/see/2, a third thing held, dark).
  The resting Board is unchanged in both modes. `see.sh OUT board@tN` holds
  the Nth thing. Final look /tmp/see/3, by the evidence pass (the sandbox
  refused the copy to /tmp/see/last again): look door 404, audit 0 findings
  and 162 waived, the wall drawn (JharokhaView changed) and unchanged. Hitch
  lines (ms/s): reveal 32.5, feed open 111.8, feed scroll 34.7, first visits
  21.4, tabs 28.4, swipe 7.8, board scroll 14.1 (10.0 last sprint, 6.1 and
  15.3 before, within its spread), study scroll 4.7; no hand: rest 0.0, tabs
  107.7, neighbours 0.0, feed open 106.8, board scroll 0.0. The walk does not
  yet hold a leaf on the Board, so the new reveal has no number of its own.
  Door wanted from the house, unchanged: `GET /v1/look` in sprint 80's shape.
  Funnel: a pin in a map or a day in a year that, pressed and held, grows a
  small card with all of it saves a tap and a screen.

- 2026-10-22 · sprint 84 (6b27308 and the commit carrying this line): the
  house's steer, the phone's own evidence first, three looks of three, chunk
  P left alone and the simulator's first-turn stall no longer chased.
  MetricKit had one 13.4 s resume on 10-17 with a 306 MB peak. The return is
  now sampled (`see.sh --resume OUT [RUNS]`). On the simulator the main
  thread is light on the return (about 1 s of late frames, SwiftUI's layout,
  nothing of the app's own heavy), but the memory was not: a whole feed seen
  once kept every card's picture drawn, 337 MB behind another app, peak 620
  (/tmp/see/r4). Now the feed keeps a few cards' worth by their bytes and none
  while away, the painting shelf keeps the last three works shown and only
  the one on the wall while away, and the shelf's quiet downloads go to disk
  without being drawn: 121 MB behind, peak 195 (/tmp/see/r3, r5). Health's
  rows are now built and encoded off the main thread, so a drain that starts
  as the app comes forward no longer holds the screen. Nothing on the phone's
  face changed (/tmp/see/1 matches /tmp/see/0 in both modes). Final look
  /tmp/see/1 (the sandbox refused the copy to /tmp/see/last again): look
  door 404; hitch lines (ms/s) reveal 29.4, feed open 109.6, feed scroll
  39.3, first visits 28.6, tabs 30.6, swipe 12.4, board scroll 10.0, study
  scroll 3.1; no hand: rest 0.0, tabs 106.3, neighbours 0.0, feed open 110.4,
  board scroll 0.0. The audit read 4 findings, then 5 when run alone
  (/tmp/see/a2): unnamed dynamic type readings in light only, on the feed's
  face the first time and on Kept the second. No feed view was changed and
  no card letters at a fixed size, so they are read as the audit's
  unsteadiness on today's rows (a picture card now leads the feed). They
  stand open, to be found in the tree and named or mended, not waived blind.
  The evidence pass hit its time limit before drawing the wall (Theme.swift
  changed): the Mac's Gallery now draws a work on hanging, not on
  downloading too. Door wanted from the house, unchanged: `GET /v1/look`;
  and the phone's next MetricKit days read against 13.4 s and 306 MB. Funnel:
  a map or a calendar holding many pictures stays quick to come back to
  when it keeps only the few on screen drawn and lets the rest go while it
  is away.

- 2026-10-19 · sprint 83 (the commit carrying this line): the read back of
  sprint 82, as the house steered, two looks of three, no Swift changed and
  chunk P left alone. Sprint 82 had pushed everything it named before its
  unit's clock cut it off (45b501a, 3863d0a, 471dd05; build 202610181913 is
  that code), so nothing was left undone on main. Seen again here: at the
  largest text (/tmp/see/L1) Home's date stands whole in two lines under
  Visitors and The feed, the Study's names slide under the thumb and fade
  short of the gear, the Board's title wraps clean; at the normal size
  (/tmp/see/0) the stills are unchanged in both modes. Final look
  (/tmp/see/1; this run's sandbox refused the copy to /tmp/see/last): audit 0 findings and 147 waived, a
  third zero in a row, the look door 404, the wall unchanged and not drawn.
  Hitch lines (ms/s): reveal 34.1, feed open 114.3, feed scroll 35.8, first
  visits 24.0, tabs 19.7, swipe 0.0, board scroll 6.1, study scroll 1.5; no
  hand: rest 0.0, tabs 109.3, neighbours 0.0, feed open 105.2, board scroll
  0.0. Door wanted from the house, unchanged: `GET /v1/look` as chunk P
  writes it. Funnel: nothing.

- 2026-10-18 · sprint 82 (45b501a and the commit carrying this line): the
  reviewer's fix, as the house steered, three looks of three, chunk P left
  alone. At the largest text Home's date had hidden its weekday under the
  two names at the head (stacked there at the accessibility sizes); it now
  begins under them and reads whole in two lines (/tmp/see/L0 before,
  /tmp/see/L1 after). His own words in the Study now select and copy like
  the house's. Two guesses at the Study's audit readings were tried and
  measured: text selection on his words, and the stamp off its glass mount;
  neither moved the audit (10, then 6 and 10, the audit unsteady as sprint
  81 said), so the glass came back. The feed's Feed and Kept, the Study's
  stamps and words and Home's date were each seen growing at the largest
  text (`see.sh --large`, /tmp/see/L1 and L3), and their readings are waived
  by identifier in ChintanAudit with the reason, with the Study's two that
  name no element (the composer). Final look (/tmp/see/3, then the same
  pass again as /tmp/see/last): the stills unchanged at the normal size,
  audit 0 findings both times (158 and 153 waived), the look door 404, the wall drawn (JharokhaView changed)
  and unchanged. Hitch lines (ms/s): reveal 26.5, feed open 109.8, feed
  scroll 40.4, first visits 28.0, tabs 28.4, swipe 3.8, board scroll 15.3,
  study scroll 1.5; no hand: rest 0.0, tabs 108.8, neighbours 0.0, feed open
  96.0, board scroll 0.0. Doors wanted from the house: `GET /v1/look` as
  chunk P writes it, still 404; and the painting shelf (`/v1/painting`,
  `/v1/paintings`, `/v1/wall/next`) keeping explicit bedroom scenes out of
  the daily rotation unless Prab overrules, the way it already leaves out
  works depicting the Gurus: today's work on Home is one. Funnel: nothing.

- 2026-10-18 · sprint 81 (3272eea and the commit carrying this line): the
  reviewer's fix, as the house steered, one look of three, nothing on the
  phone's face changed and nothing deeper built in chunk P. Every look folder
  now carries its evidence: `see.sh --evidence OUT` takes the stills, asks
  the look door, runs the walk, draws the wall when the wall changed, and
  names it all in EVIDENCE.txt; the brief takes the final look that way.
  First run (/tmp/see/1; the same pass again is /tmp/see/last): six stills unchanged, the
  look door 404 so the stills are the shipped look, 48 contact sheets, the
  audit at 10 findings (Home's date line may clip at larger type; the
  Study's time stamp and bubbles and one unnamed element do not take dynamic
  type), wall unchanged so not drawn. Hitch lines from the one walk (ms/s):
  reveal 33.6, feed open 110.8, feed scroll 36.5, first visits 30.3, tabs
  31.6, swipe 3.8, board scroll 10.3, study scroll 3.1; no hand: rest 0.0,
  tabs 113.7, neighbours 0.0, feed open 98.4, board scroll 0.0. The second
  pass (/tmp/see/last) read within a few ms/s of these, and its audit found
  14: the same 10 plus the feed's two face names not taking dynamic type, in
  both modes, which the first pass did not reach; the audit is not steady
  from run to run, so read two before calling a finding gone. Door wanted
  from the house: `GET /v1/look` as chunk P writes it, still 404. Funnel:
  nothing.

- 2026-10-16 · sprint 80 (4009f5c and the commit carrying this line): the
  reviewer's fix, as the house steered, two looks of three, nothing on the
  phone's face changed. The app now reads its look from the house (chunk P,
  slice 1): `GET /v1/look` with every refresh of Home, kept for the next
  open, each colour, the spacing and the foot drawn from it where it speaks
  and from the shipped look where it does not. The house has no door yet, so
  the phone is drawn exactly as before (/tmp/see/1, Home, the Board and the
  Study, light and dark); an invented look turning the gilt to a pale blue
  and the plaque cool was seen taking the Board's day names, its active tab
  and its leaves in both modes (/tmp/see/1 board@look). And on the Mac wall,
  once the mail door has missed for a few minutes' reads, "house quiet since"
  and the hour it last answered stands under the Imbox in the column's small
  italic, so a still Imbox is never taken for an empty one; it leaves at the
  next answer. Seen in the wall's own drawing with the invented Imbox
  (/tmp/see/wall1 column-quiet-self, beside column-self without it); every
  real poll said `mail same`. Doors wanted from the house: `GET /v1/look` as
  chunk P now writes it, 404 until then; and `/v1/mail`'s `who` shaped as a
  short name for a person, a name and not an address or a list. No hitch
  numbers (nothing on the phone moved). Funnel: nothing.

- 2026-10-15 · sprint 79 (2921487 and the commit carrying this line): the
  reviewer's fix, as the house steered, one look of three; the phone's look
  and its hitch numbers left alone. The Mac wall's mail column (chunk O):
  under the week's things, past a short gilt hairline, the Imbox, four
  letters at most, each the sender small with when in gilt and the subject
  under it in the serif, then "and 2 more in the Imbox" when there are more.
  A click on a letter opens it in HEY in the browser; nothing is sent or
  filed from the wall. Read with the board every minute, a new letter fading
  in; a house without the door shows no column. Seen in the wall's own
  drawing with an invented Imbox under the invented week (/tmp/see/wall1
  column-self) and against the real house, which already answers the door
  (wall-self; every poll said `mail same`); the column ends well above the
  detailed label. The phone re-seen unchanged (/tmp/see/1). Door used:
  `GET /v1/mail` as chunk O wrote it, `at` read as ISO 8601 or seconds,
  `id` as a word or a number. No hitch numbers (nothing on the phone moved).
  Funnel: nothing.

- 2026-10-15 · sprint 78 (73714a6 and the commit carrying this line): the
  reviewer's fix, as the house steered, two looks of three, nothing on the
  phone's face changed. Sprint 77 photographed as it stands: today's scroll
  whole with its mount and both seals, Home, the Board and the Study, light
  and dark (/tmp/see/0, and /tmp/see/1 and /tmp/see/last after, the same).
  Then the board scroll sampled. The walk with no hand now scrolls the Board
  to its foot and back twice ("board scroll, no hand", about 27 s in, so
  `see.sh --hitches --sample --at 27 OUT` samples it). Medians of three:
  before, with the hand, board scroll 13.9 ms/s (13.9 7.1 16.3, /tmp/see/h0);
  after, with the hand 11.3 (11.3 9.8 13.9), with no hand 0.0 (2.9 0.0 0.0,
  /tmp/see/h1). The sample caught UIKit's scroll animation running and the
  main thread waiting in 263 of 291 samples: the Board's own scroll is under
  10 and under 5, and what stays over 10 is the test hand reading the
  accessibility tree at each fling, which a phone never does. So no change to
  the Board; read board scroll by its no-hand line from here. Other medians:
  reveal 27.8, tabs 18.6, study scroll 6.1, swipe 3.8, tabs with no hand
  108.6 and feed open with no hand 101.1 (the next costs worth a sample). No
  new door. Funnel: nothing.

- 2026-10-14 · sprint 77 (11c94e2 and the commit carrying this line): the
  reviewer's fix, as the house steered, three looks of three. The phone's
  side trim is off: today's scroll stands whole again with its mount, and
  the two seals at its left edge are no longer halved, light and dark
  (/tmp/see/1, /tmp/see/2 and /tmp/see/last). Then the next product slice,
  the Mac wall's done by a click (chunk O): a click on a thing in the week's
  column opens a gilt Done under it, a click on Done tells the house and
  the thing fades out once the house has it. Seen in the wall's own
  drawing (/tmp/see/wall2 first, the Done hugging the next thing;
  /tmp/see/wall3 with room below it). The first look showed nothing open:
  the real board read in before the invented week and spent the eyes'
  open; mended. Door wanted: none new; `POST /v1/done` as the phone uses
  it, and the house's border trim with a new fit word. No hitch numbers
  (nothing that moves on the phone was touched). Funnel: nothing.

- 2026-10-14 · sprint 76 (99936d0 and the commit carrying this line): the
  reviewer's fix, as the house steered, three looks of three. First the
  board scroll walk, and the reveal did not hold: board scroll 34.5 ms/s,
  median of three (/tmp/see/h0; sprint 72 had 6.3). Each name crossing the
  fade set state on the whole Board, so every leaf was redrawn under the
  moving scroll. The name now keeps its own state (ShelfName): 12.5
  (/tmp/see/h1). Drawing its glass only once shown read 14.6 (/tmp/see/h2,
  reverted); no reveal at all read 12.7 (/tmp/see/h3), so the reveal is now
  free and the rest is the board's own, still over 10. Then Home judged edge
  to edge: the house had not recut (every fit still "mirror"), and today's
  scroll stood with a pale mount and a dark lip down both sides of Home, the
  Board and the Study. The phone now cuts an even side border before showing
  the work; the work meets the glass at both edges, light and dark
  (/tmp/see/0 before, /tmp/see/1 and /tmp/see/last after). Other hitch
  medians after: reveal 30.0, tabs 21.6, study scroll 7.7, swipe 3.8. Door
  still wanted: the house's trim of a plain field and of head and foot
  borders, with a new fit word. Funnel: nothing.

- 2026-10-13 · sprint 75 (bf76c20 and the commit carrying this line): the
  reviewer's fix, as the house steered, two looks of three. On the Board
  every leaf, the error line and the held heading's plaque take the Study's
  12 point corner; and a shelf's name waits, unseen, until its first leaf
  has come up 36 points clear of the foot's fade, then eases in, so the
  board at rest no longer ends on a lone "Later" ghosting over the tabs
  (/tmp/see/0 before, /tmp/see/1 and /tmp/see/last after, light and dark;
  /tmp/see/2 scrolled to the last thing, its name standing over it). The
  eyes: Home's two pictures were one file because Home is drawn dark in
  both modes by its own choice (JharokhaView's colour scheme), so its dark
  shot was real all along; see.sh now waits for the simulator to say back
  the mode it holds before each mode's first launch, and prints "ONE
  PICTURE" for any tab whose light and dark are the same bytes, so the
  reviewer reads it as said rather than as a lost shot. Door wanted: the
  house trims a photographer's plain field before composing (backlog, "The
  plain field"). No hitch numbers (nothing that moves was touched).
  Funnel: nothing.

- 2026-10-13 · sprint 74 (c119b0c and the commit carrying this line): the
  reviewer's fix, as the house steered, one cycle of three. The three
  largest-text bugs from sprint 65, mended: on Home the painting's label
  held hangs whole from the head, Visitors and The feed stepped away, where
  its first lines had run off the phone under them; in the Study a name
  held stands whole above the composer, its word for the house in reach,
  where it had run under the composer onto the tab bar; and the names that
  slide under the gear dissolve before it instead of being cut. And the
  Study is one geometry: chintan's answers take the same 12 point corner as
  his own words and the composer (/tmp/see/0 and /tmp/see/0large before,
  /tmp/see/1, /tmp/see/1large and /tmp/see/last after; light and dark at
  the default, the held states at the largest text). No hitch numbers
  (nothing that moves was touched). No new door. Funnel: nothing.

- 2026-10-12 · sprint 73 (2077640 and the commit carrying this line): the
  reviewer's fix, as the house steered. In the Study his own words and the
  composer stand on bone glass in light and lamp black in dark, square
  cornered (12 points) with a gilt hairline, graphite or bone ink; the brown
  smoke and the capsule are gone, and the send mark is a gilt square when a
  word is ready (/tmp/see/0 before, /tmp/see/1 and /tmp/see/last after,
  light and dark). The feed's cards drop a body that is only an address, a
  feed's link lettering, or the title again: a news card that read as two
  addresses and a points count now shows its title alone (/tmp/see/2
  before, /tmp/see/3 after); rows kept on the phone are read the same way.
  The feed's rise is no longer measured, and the metrics door is no longer
  wanted. Door wanted: the house shapes news, X and Reddit rows so `text` is
  the thing's own sentence or empty. Funnel: nothing.

- 2026-10-12 · sprint 72 (6932b7f and the commit carrying this line): the
  reviewer's fix, as the house steered, one run. The feed's cards drawn
  lighter: a cut text fades under a wash of the plaque's own colour, not a
  mask, and the painting card's label and a picture still coming stand on a
  flat smoke, not blurred glass; the look is unchanged, light and dark
  (/tmp/see/2, /tmp/see/3, /tmp/see/last). Hitches, Debug, median of three:
  before (/tmp/see/h0) feed open 110.5 ms/s, no hand 105.2, feed scroll
  41.3, tabs 19.6, reveal 32.0, study scroll 7.8, board scroll 9.6, swipe
  0.0, tabs with no hand 113.6; after (/tmp/see/h2) feed open 108.7, no hand
  103.5, feed scroll 38.1, tabs 18.4, reveal 32.8, study scroll 9.4, board
  scroll 6.3, swipe 0.0, tabs with no hand 109.6. Flat, so the cells are not
  the cost. The twin held back until the pane had risen was tried and made
  it worse (/tmp/see/h1: 130.1, no hand 124.5) and was reverted. Next run:
  the Study's bubbles and composer (backlog). Door still wanted: GET
  /v1/metrics/last. Funnel: nothing.

- 2026-10-11 · sprint 71 (41647cc and the commit carrying this line): the
  reviewer's fix, as the house steered. The feed's rise read in a Release
  build first, median of three (/tmp/see/h-rel): feed open 101.4 ms/s, no
  hand 89.7, feed scroll 38.6, tabs 13.5, reveal 28.5, study scroll 10.8,
  board scroll 0.0, swipe 0.0, tabs with no hand 111.1 (one first-turn stall
  near 730 ms); the same as Debug, so no cell code was touched. His phone's
  MetricKit is not readable from yantar; the door wanted is in the backlog
  (`GET /v1/metrics/last`). Then the feed's one visible defect: away from
  the house with the house gone quiet, the heading's line read in two lines
  and dropped the first card; it is now one short line, "house quiet since
  9:50 PM" (the date on another day), the whole sentence kept for VoiceOver,
  and the first card sits where it does on the road, about 35 points higher
  (/tmp/see/0 before, /tmp/see/3 and /tmp/see/last after, light and dark).
  The eyes: the hitch walk gains `--release`, and see.sh now installs its
  Debug app by name, since the Release one beside it had been taken first
  (/tmp/see/1 and /tmp/see/2 were that stale app). Door wanted: GET
  /v1/metrics/last. Funnel: nothing.

- 2026-10-11 · sprint 70 (the commit carrying this line): the reviewer's
  fix, as the house steered. The cards stand on the bone by their gilt
  hairline alone: the 12 point shadow is gone from the plaque (the feed's
  cards and word, the study's answers) and from the painting card, light and
  dark (/tmp/see/2, /tmp/see/last). The feed's fresh read waits until the
  sheet has finished rising, by its own transition, and a card is drawn, two
  seconds at most; a read begun as the app comes to the front waits the same
  way. Feed open, median of three (/tmp/see/h1): 99.8 ms/s (97.1 before),
  no hand 91.3, feed scroll 34.3, tabs 17.2, reveal 28.9, study scroll 7.8,
  board scroll 0.0, swipe 0.0; flat, so the read was not the cost, and a
  sample (/tmp/see/h2) puts it in the sheet's first cell layout (backlog).
  No new door. Funnel: nothing.

- 2026-10-11 · sprint 69 (48f0882, 854b898, and the commit carrying this
  line): the reviewer's fix, as the house steered. hawa's six-times replay
  cleared: one word said in hawa's room, the app left and brought back three
  times, and a stand-in house on the Mac heard one POST and its polls, nothing
  more, in a hand run and in see.sh's light and dark (count 1 and 1,
  /tmp/see/1). The copies hawa saw were the eyes' own word, said to the real
  room on every look; the eyes now say it to `scripts/standin.py` only. Feed
  open after the every-open read, median of three (/tmp/see/h0): 97.1 ms/s
  (75.9 before the read), no hand 86.5, feed scroll 34.1, tabs 17.1, reveal
  31.8, study scroll 4.6, board scroll 0.0, swipe 0.0. The feed's pane is
  bone in light, no longer brown where the painting showed through its
  glass; its cards stand on it like plaques on a wall, and dark is unchanged
  (/tmp/see/2, /tmp/see/last). No new door. Funnel: nothing.

- 2026-10-11 · sprint 68 (ea39901 and the commit carrying this line): the
  feed from anywhere, as the house steered. The feed is read again on every
  opening, every return to the app and every pull (the five-minute gate is
  gone), the phone's copy painted first; the house is given six seconds.
  When it answers, the app asks `/v1/feed/away` once a run and keeps the
  road (url, mark, key) in the Keychain, never shown. When it does not, the
  feed reads the worker with the key as a bearer and `chintan-ios/<build>`
  as its agent: the same cards, and on the heading's baseline, set right, a
  caption, "from the road", or "the house has not pushed since 7:20 PM" when
  stale; Kept stays as the phone held it, plus any row the road calls kept.
  Marks go the way the feed last came, wait when unheard, and are never
  sent twice at once. Seen: home (/tmp/see/1, /tmp/see/5), away with a
  refusing address, 129 rows by the road (/tmp/see/3, /tmp/see/4), stale
  staged in Debug (`feed-stale`), and a like made away heard by the road,
  0 marks left waiting (`*.pending`). The eyes gain `see.sh --signed`
  (signed to run locally, so the simulator app has a Keychain; unsigned,
  the road was never kept, /tmp/see/2) and `-away` tabs. Left: the stale
  line wraps and lowers the first card (backlog). Door used: GET
  /v1/feed/away, live. Funnel: nothing.

- 2026-10-11 · sprint 67 (5a95899 and the commit carrying this line): the
  reviewer's fix, as the house steered, in part. The painting card's soft
  ground is now the picture cut to 40 pixels and softened once, away from
  the screen, drawn large; it looks as before and alone moved nothing
  (feed open 98.9, noise). The sample showed the real costs: every card
  made date formatters on every drawing (now read once per stamp), and
  the pane read its copy and pictures as it rose (now warmed while Home
  rests, the house's fresh rows asked once the pane has risen, and saved
  away from the screen). The pane letters only Feed and Kept under its
  grabber, with room for the gilt rule, and its foot fade is short, so the
  first card's heart, retweet and star read at rest (seen light and dark,
  /tmp/see/2 to /tmp/see/5, /tmp/see/last). Hitches, median of three
  (/tmp/see/h0 before, /tmp/see/h5 after): feed open 86.5 to 75.9, feed
  scroll 38.8 to 31.4, study scroll 9.3 to 9.2, board scroll 3.1, tabs
  24.5 to 18.3, reveal 29.2 to 29.3, swipe 0.0; the meter's own walk now
  opens the feed, "feed open, no hand" 61.5. Not met: feed open under 10
  and study scroll under 5; what is left is UIKit's sheet building the
  first cells and the test hand's swipes (backlog). The eyes gain `see.sh
  --hitches --sample --at S`. No new door. Funnel: nothing.

- 2026-10-11 · sprint 66 (9d5f039, 3b761e0, and the commit carrying this
  line): the reviewer's fix, as the house steered. hawa's clear mark no
  longer hangs over the conversation: it closes the room under the last
  word said, a short gilt hairline and the word in its gilt frame on a
  mount, centred, and the room scrolls to it as words come, so it never
  covers a word, a name or the gear (seen in light and dark, /tmp/see/1 and
  /tmp/see/5; see.sh gains `study@in-hawa`, the room with nothing said).
  The feed re-shot after sprint 65's last commit, unchanged and whole. The
  walk now opens The feed from Home, scrolls it, swipes the first card away
  for real (folded on the phone alone, `--feed-staged`, so the house is
  told nothing), turns to Kept and lets the pane go from its grabber; its
  first try dragged from the timeline's head, which is a pull to refresh,
  and walked the rest of the app inside the pane (walk2). The audit reads
  the pane on both faces: its one real finding, an unnamed space at the
  timeline's foot, is gone; a card's clipped text is waived by name, as the
  Board's reasons are. Audit (walk3): 10 findings, none on the pane, the
  same Home and Study readings sprint 53 named. The pane's first hitch
  numbers, and a fix: a kept picture was read and decoded on the main
  thread as the pane rose; now off it, fading in as before. Hitches, median
  of three (/tmp/see/hitches4): feed open 91.2 ms/s (139.1 in walk3
  before), feed scroll 32.9, tabs 25.1, reveal 31.2, swipe 3.9, board
  scroll 1.5, study scroll 13.1. Walk3 has no tap notes. Left: the pane's
  opening and scroll still over 10 (backlog). No new door. Funnel: nothing.

- 2026-10-11 · sprint 65 (32690df, e1d8bdf, and the commit carrying this
  line): the feed, round two, as the house steered. A card whose row
  carries `image` opens on that picture, edge to edge across the top of
  its plaque, held at 16:10 in smoked glass from the first paint so
  nothing below it moves, faded in as it comes. Pictures are cut to the
  phone's width once and kept in Caches/feed-pictures; what leaves the
  feed and Kept leaves the phone. A row of kind "art" is the painting's
  own card: the picture whole (never cropped) and full bleed over its own
  colours drawn soft, the title in the serif italic and the medium and
  credit on a smoked mount at its foot, as the label sits on Home; a tap
  opens the museum's page. Kept shows the same cards; a slam dunk keeps
  its gilt rule on either face. One widening, on this steer: the brief's
  one host now has one exception, the feed's pictures, fetched over https
  only from the address the house names, in an ephemeral session with no
  cookies (a house path is still asked of the house). Seen in light and
  dark (/tmp/see/1, /tmp/see/2, /tmp/see/last): the day's painting card,
  a news card with its page's picture (the eyes' new `feed-picture`
  scrolls to it), the painting on Kept. The bug hunt over every screen at
  the default and the largest text, light and dark (/tmp/see/3,
  /tmp/see/5, walks 4 and 5), found and fixed: a kind that only repeated
  its source ("news news") is said once; cards slid hard under the
  sheet's top edge and now dissolve into it; Visitors had no mount
  beside The feed's and read weaker on a bright head, now both stand on
  the same smoked glass; hawa's name dropped off the Study's strip once
  its room held words (the backlog's bug from sprint 63), and the clear
  mark now hangs under the gear. The first try at that hung the mark on
  the strip over hawa and the gear, and walk 4 caught it ("the gear did
  not open Settings", "a tap on chintan did not open it"); fixed, walk 5
  has no tap notes. The walk now taps clear, checks all four names and
  says Cancel. Found and not fixed, the cycles spent: three defects at the
  largest text only, all older than this sprint (backlog). Hitches
  (walk5): tabs 25.0 ms/s, reveal 28.2, swipe 0.0, board scroll 1.5,
  study scroll 0.0. No new door: /v1/feed's `image` and kind "art" are
  the house's of today. Funnel: nothing.

- 2026-10-11 · sprint 64 (c35179d, 3f0cf04, and the commit carrying this
  line): the feed, as the house steered. A second name stands beside
  Visitors at Home's head, "The feed" on its smoked mount, and opens a
  pane over the painting: a timeline of the house's rows newest first, each
  on a plaque with its source in gilt small capitals and its kind beside
  it, the title in the serif, up to four lines of text and then a fade, the
  time since at the right, a gilt rule down the left edge of a slam dunk.
  Under each card a heart, a retweet mark and a star; a swipe left folds
  the card away. A tap opens the link in Safari inside the app, or reads a
  note with no link in full, and tells the house seen once (never over a
  keep). Its second face, Kept, is his profile from /v1/feed/kept. Every
  mark shows at once and posts behind it; a mark the house does not hear
  waits in the phone's copy and goes on the next open; a refusal puts the
  card back with one line. The copy lives in Application Support and opens
  at once, read again when five minutes old or on a pull. VoiceOver reads
  each card as one element, the marks and the fold as its actions; at the
  largest text the head of a card takes two lines and Home's two names
  stand one over the other. Seen with the real rows in light and dark
  (/tmp/see/1 to /tmp/see/4, /tmp/see/last): a like filling the heart, a
  keep showing on Kept and coming off again, a fold, a link opening, a
  slam dunk's rule. Fixed on the way: the kept mark first stood on a beige
  disc (now heavier and in full gilt), and at the largest text the new
  name squeezed Visitors into three broken lines. No hitch numbers: the
  walk does not reach the pane yet (backlog). No new door; the feed doors
  are noted above. Funnel: nothing.

- 2026-10-11 · sprint 63 (9d2f1bd, and the commit carrying this line): on
  the house's steer (the gear and the four names in the Study answered no
  tap on the phone), they answer again. The cause: hawa's empty room draws
  its line at the top of the conversation over a pool of shade 70 points
  wider than the line on every side, and that shade reached up over the
  whole header and took every tap there; the line and its shade now let
  touches through, and look exactly as before. Reproduced by the walk on
  the simulator: from darban and yaar the taps landed, from hawa's empty
  room a tap on chintan did nothing; after the fix, from hawa's room the
  gear opens Settings, chintan opens with the gilt rule, a hold grows the
  plaque and a slide onto its last line opens the word for the house
  (/tmp/see/walk1, stills /tmp/see/1, /tmp/see/last). The walk now taps
  the gear from hawa's room and notes any name that does not open. Hitches
  (walk1): tabs 23.5 ms/s, reveal 31.5, swipe 0.0, study scroll 4.7.
  Seen on the way, not mended: hawa's name is cut off the header when its
  room holds words (backlog). No new door. Funnel: nothing.

- 2026-10-07 · sprint 62 (e68ff0d, and the commit carrying this line): a
  thing has one face, as the house steered. The Board's leaf titles are now
  lettered in the serif Home uses for the same thing (body size, so a title
  that wraps still keeps its gilt hour after its last word); the reasons
  under them stay in the text style, so the eye reads the name first and
  the detail second. Seen in one cycle (/tmp/see/1, /tmp/see/last): in light
  and dark every title on the Today and weekday shelves reads as Home's
  line does, the hours in small capitals beside them, nothing reflowed or
  clipped. The first turn's stall left alone until MetricKit from the phone
  reports a hang or a hitch ratio. No walk film and no hitch numbers:
  nothing moves differently. No new door. Funnel: nothing.

- 2026-10-04 · sprint 61 (the commit carrying this line; no app change):
  the first turn's stall measured, as chunk G asked (`see.sh --hitches
  --sample`, three runs each). Tabs with no hand 121.2 ms/s median (121.2,
  22.8, 122.1), one late frame of 801, 130 and 820 ms on the turn to the
  Board. The sampled stacks name it: the Board is the first page drawn
  through RenderBox, and its first frame waits on the simulator's Metal
  server twice, for RenderBox's device and then for the texture its
  shadows and faded edges draw into. Three warm-ups tried and measured, a
  moment after launch while nothing moves: the device made off the main
  thread with one flat drawn point (110.4: 110.4, 115.9, 107.0); a shadowed
  point kept drawn (105.7: 3.1, 106.8, 105.7, the device off the turn, the
  texture not); a full-screen unseen copy of the Board's effects (110.2:
  113.0, 110.2, 110.0, neither). None moved the median, so all were
  reverted and the app is as it was (/tmp/see/0, /tmp/see/last). Every
  other window held: swipe 7.6, board scroll 6.0, study scroll 0.0,
  neighbours 0.0. Next is the phone's own number from MetricKit, not more
  warming. No new door. Funnel: nothing.

- 2026-10-04 · sprint 60 (3329dc1, and the commit carrying this line): the
  phone again, the Mac wall put down. The Board's reasons now stop on a
  whole word: a closed thing's two lines are measured at the leaf's own
  width and text size and cut after the last word that fits, its stray
  comma or bracket dropped, an ellipsis after (an invented "...bring the
  receipt..." where it once read "...bring the rec..."). And the next three days are
  always named: the week still ends on Sunday, but never sooner than three
  days on, so on a Saturday Monday and Tuesday stand on their own shelves
  instead of under Later. Seen on a Sunday (/tmp/see/1, /tmp/see/2):
  Tomorrow, Tuesday and Wednesday each on its own shelf, Later from Friday,
  the held heading's tally "three today, one tomorrow, two Tuesday, one
  Wednesday, two later", every closed reason ending on a word in both
  modes, an opened one whole. The 723 ms stall was not measured: walk.sh
  needed an approval this run could not give, so nothing was touched for
  it; read from the meter's own code, the window opens nine seconds after
  launch, so the guest book is not the cause (chunk G now names the next
  suspect). No new door. Funnel: a reminder's note that ends on a whole
  word, and the next few days named by their weekday even across a
  weekend.

- 2026-10-03 · sprint 59 (f1e5853, and the commit carrying this line): the
  Mac wall's label at the bottom right reads on a pale work (chunk O). Its
  shade is now held dark across the label before it falls away, as the
  column's was in sprint 58 (corner 0.78, half way 0.6), and reaches
  further (720 units for the detailed card, 640 for the basic). Seen by the
  wall's own drawing (/tmp/see/1 and /tmp/see/2, the display still could
  not be photographed, nothing installed): the detailed card with the
  painting alone on a pale prairie reads all six lines, the ground behind
  its first words about a quarter darker than the bare work (105 against
  136); the basic label on the same work, which first stood on almost no
  shade (127 against 122), now does (107 against 136); on a darker work
  the long credit line reads whole. wall.sh gains `label` (`--open alone
  --letters detailed`). The phone is unchanged (/tmp/see/0). No walk film
  and no hitch numbers: nothing moves differently. No new door. Funnel:
  nothing.

- 2026-10-03 · sprint 58 (a3ac706, and the commit carrying this line): the
  Mac wall's week column, seen at last (chunk O). yantar's display still
  could not be photographed ("could not create image from display", the
  window never reported full screen), so the wall now draws itself: wall.sh
  signals it and keeps its own drawing of the window beside each photograph
  (/tmp/see/wallN/NAME-self.jpg). The first drawing (/tmp/see/wall1) showed
  the column whole at the top right, Today and Tomorrow in gilt, the
  invented week's things in the serif with their hours apart, nothing
  colliding with Visitors or the label; and on a pale work its shade fell
  away before the column's left edge, so the first words of each line sat
  on bare paper. The shade is now held dark across the column's width
  before it falls (corner 0.78, half way 0.6): on a pale screen the ground
  behind the first words measures about a quarter darker than the bare
  work beside it and the lines read (/tmp/see/wall3, `column-self`). Seen
  too, and left for the next run: the detailed label on a pale drawing with
  the painting alone loses its second line. The phone is unchanged
  (/tmp/see/0). No walk film and no hitch numbers: nothing moves
  differently. No new door. Funnel: nothing.

- 2026-10-02 · sprint 57 (9150e63, and the commit carrying this line): the
  Mac wall's board column and its minute's read (chunk O, the house's steer).
  The walk first, as asked: test hand (ms/s) reveal 46.5, first visits
  33.7, tabs 26.3, swipe 3.9, board scroll 13.6, study scroll 3.1; no hand,
  rest 0.0, tabs 114.6, neighbours 0.0. The tabs line is one frame: a 723 ms
  stall on the first turn, 0.7 s into the window (the other two hitches
  together 31 ms, so 4.7 without it, under sprint 42's 7.8). One run only:
  whether the stall is the book Home now fetches on opening wants
  `walk.sh --hitches` with three runs before anything is touched. The
  build: on the Mac, today's things leave the foot under the date and stand
  with the rest of the week in a narrow column at the wall's top right,
  over a short shade from the corner. Each day's name is small in gilt, its
  things in the serif with the hour apart, a thing past due in saffron,
  nine at most and then "and N more this week". The wall reads the board
  again every 60 seconds while it is in view and rests when hidden or
  asleep. A read that finds nothing new moves nothing; a new thing fades in.
  Seen: both Mac builds green; the wall's own words show the read working
  (one read at 60 s in the first look, six reads ten seconds apart at the
  eyes' pace, every one "same"). NOT seen: yantar's display could not be
  photographed in either look ("could not create image from display", the
  window never reported full screen), so no picture of the column, and
  /Applications/Chintan.app was left as it was. The phone is unchanged
  (/tmp/see/0, /tmp/see/2 `jharokha@day`: the day's things still under the
  date). No new door. Funnel: nothing.

- 2026-10-02 · sprint 56 (31bcac7, and the commit carrying this line): the
  guest book names the pages (chunk H's last slice, app side). A visit's
  journey no longer reads as the site's paths with their slashes: each
  page is lettered in words, the front page as before, a path like
  "/field-notes/rain" as "Field notes, rain", and the site's own title
  wherever the house gives one. Two things the first look showed, mended
  the same run: the person's way back ("book") sat on the top edge of
  their plaque, and now stands clear above it; and a person whose network
  the house could not tell read "? · 3 visits", and now simply starts at
  the visits. Seen in both modes (/tmp/see/1, /tmp/see/2, /tmp/see/3,
  `jharokha@person`, `jharokha@book`); Home is unchanged. No walk film and
  no hitch numbers: nothing moves. The door wanted: `GET /v1/visitors/VID`
  gives each step an optional `"title"`, the page's own name as the site
  letters it (its heading or its <title> without the site's name), absent
  when the site has no such page; the app reads it when present and says
  the path in words when not. Funnel: nothing.

- 2026-10-01 · sprint 55 (d2e8726, and the commit carrying this line): the
  guest book says someone came (chunk H). Home now asks the house for the
  book with the day, and when anyone has visited the site since he last
  opened it, a single gilt point stands after "Visitors" at the head of the
  wall; VoiceOver says "someone new". Opened, the book hangs the same point
  in the margin of each of those people's leaves, the place names still
  flush with the lines under them; closed, the point on Home goes. Never a
  count, never a badge. The first look staged a week back and found nobody
  (the newest visit was eight days old), so the eyes now stage a month
  (`jharokha@newcomers`, `jharokha@book`); the first book look put the point
  inline and pushed each place off the column, so it moved into the margin
  (/tmp/see/3, both modes). Home without the mark, the Board and the Study
  are as before. No walk film and no hitch numbers: nothing moves but a
  fade. No new door (`/v1/visitors` as it stands). Funnel: a quiet mark on
  the opening screen when something new has arrived since you last looked,
  so a returning person sees at a glance that there is something to open.
- 2026-10-01 · sprint 55 (4455ad6, and the commit carrying this line):
  Home at the largest text (chunk I's last open slice). The live day had
  nothing due, so the eyes gain `jharokha@day`, an invented day of three
  things (a bill past due, a call before 5 PM, a return this evening), and
  `tN` holds one of them when the real day is empty. The first look at the
  largest size (/tmp/see/1) showed the hour already under its title once
  the row turns into a column there ("Water bill payment", then "since
  Tue" under it, no word broken), and the held plaque running up under
  Visitors and off the top of the phone, its date cut in half. The plaque
  now hangs from just under Visitors at those sizes and grows down, whole,
  over the day (/tmp/see/2). At the normal size nothing moved: the hour sits
  beside its title and the plaque rises from the day as before (/tmp/see/3,
  both modes). No walk film and no hitch numbers: the motion is the same
  plaque's scale from a new anchor. No new door. Funnel: nothing.
- 2026-10-04 · by hand (chintan, the study line): hawa's room keeps its
  conversation on the phone until he clears it. His word at 17:42: the room
  "clears too soon even if I exit the app ... it should keep the
  conversations unless I clear them", with a clear button. The store now
  files hawa like the other rooms (its file goes when cleared), the view no
  longer empties on background or on leaving the study, and a gilt clear
  mark sits beside the gear in hawa's room while it holds something; it
  asks once, then empties the phone and tells the house (/clear on the say
  door), which clears its own mind and the Telegram chat. The runner's side
  (hawa.py: no idle cutoff, park and resume across restarts, the other
  rooms' talk carried into every turn) shipped the same hour.

- 2026-10-01 · sprint 54 (4083c23, and the commit carrying this line): the
  version line (chunk F). Settings now closes the way a catalogue does: a
  short gilt hairline, then "chintan, build N" in gilt small capitals and
  "made" with the day under it in bone, centred on the painting below the
  last room, so the TestFlight build in his hand can be told apart at a
  glance. The build is CFBundleVersion (ship.sh stamps it; the simulator
  reads 1), the day the executable's own date. The first look (/tmp/see/1)
  put the day under the scroll's faded foot by the home indicator; the
  colophon now keeps 36 points of its own below it and reads whole in both
  modes (/tmp/see/2). The eyes gain `settings@foot`. No walk film and no
  hitch numbers: nothing moves. No new door. Funnel: a line at the foot of
  settings naming the version and the day it was built, so someone writing
  in about a problem can say which one they have.

- 2026-09-30 · sprint 53 (dd817bc, and the commit carrying this line): the
  audit's last ten, read against the largest text (chunk 0). The look at
  the largest size (/tmp/see/large0) showed two things a person would hit
  in the Study: the send mark stayed a small fixed 17 point arrow beside a
  field three times its height, and the empty composer's prompt was cut to
  "A word for...". Now the arrow is the body style (capped at accessibility
  2) in a circle that scales from 42 to at most 72, and at the accessibility
  sizes the prompt says "To chintan" (the room's name), which reads whole
  (/tmp/see/1). At the normal size nothing moved (/tmp/see/2, the same as
  /tmp/see/0). The audit still counts ten, so they are the audit's own
  readings: the unnamed "unsupported" and "clipped" pair in the Study are
  not the field (an explicit body style on it changed nothing, undone) and
  most likely UIKit's own placeholder label; the stamp and first word's
  "partially unsupported" are the top of a bottom-anchored conversation,
  and the largest look shows the conversation's words at full size; the
  date's "clipped" is whole in sprint 52's largest look. Each of the ten is
  a candidate to waive by name, with these reasons. No walk film and no
  hitch numbers: nothing moves differently. No new door.

- 2026-09-30 · sprint 52 (b492667, 0759544, and the commit carrying this
  line): the audit, its oldest finding closed (chunk 0, the house's 09-27
  steer). The unnamed full-screen element on every screen since sprint 12
  was each page's own shade, and the cause was the pager, not the shade:
  `.accessibilityHidden(t != tab)` said false of the page in view, and on a
  page that is not a container, false reaches every element inside it and
  undoes their own `hidden(true)`. So VoiceOver on the page in view met the
  shade, the foot's hairline and every other hidden decoration as blank
  elements. Each page is now `.accessibilityElement(children: .contain)`
  first, then hidden when out of view. Rule: never put an accessibility
  modifier with a false value on a bare page. The audit now writes the tree
  it read (tree-SCREEN-LOOK.txt), which is how the shade was named. Two
  dead ends, undone: redrawing the shade as a Canvas, and padding it past
  the safe area instead of ignoring it (XCUI's tree lists every view,
  hidden or not; only the audit's count tells). At the largest text (look
  2, `--large`), next sat on "18th century". It now stands under the label
  in the label's column, capped where the label is. The date may take a
  second line, and did, whole. Seen in both modes (/tmp/see/1, /tmp/see/4)
  and at the largest text (/tmp/see/3/large): Home, the Board and the Study
  are unchanged at the normal size, and next is a few points higher. Audit
  20 to 10 findings, none unnamed. Left, the ten: the date still reads
  "text clipped" though the largest look shows it whole, so it should be
  waived by name if a second look agrees. The Study's first stamp and first
  word read "partially unsupported"; they are the top of a bottom-anchored
  conversation, pushed off the top as the text grows.
  And one unnamed "unsupported" plus one "clipped" in the Study, likely the
  composer's prompt, cut to "A word for..." at the largest text. No walk
  film and no hitch numbers: nothing moved, though the pages' accessibility
  shape changed, so the next walk should read its no-hand tabs line against
  sprint 42's 7.8. No new door.

- 2026-09-29 · sprint 51 (7da5b66, and the commit carrying this line): the
  Board's bodies read clean (the house's 09-27 steer). The first look
  (/tmp/see/0) showed the reasons under three of today's things with a stray
  mark where the house's bracket had closed before a comma or a stop:
  "A-2231;, the site", "Main and Elm;. Each", "from 09-24;. Why".
  The bracket now simply drops when punctuation already follows it, and
  becomes a semicolon only when a word does. The iCloud leaf lettered the
  vault's backticks around its command. A leaf's reasons now carry no
  backticks or bold marks. Seen in both modes (/tmp/see/1 and /tmp/see/2,
  `board` and `board@4`, the iCloud leaf opened): every reason reads as a
  sentence. Home and the Study are untouched. No walk and no hitch numbers,
  since nothing moved. No new door.

- 2026-09-29 · sprint 50 (015376b, and the commit carrying this line): ship
  is mended, on the house's steer. Run 36385134219's archive failed because
  the widget brought App Groups into both targets and the profiles carry
  none. Both targets now carry no App Group: the app's entitlements lose
  it, the widget's entitlements file is gone, and the widget asks the house
  itself by the address the build carries (House.swift, ChintanHouse in both
  Info.plists, filled from CHINTAN_HOUSE by ship.sh), keeping its last
  picture in its own container. The app reads that same address when none
  is typed, so a fresh install finds the house with no settings at all. The
  simulator build is green and the six stills (/tmp/see/1) match sprint 49's:
  the phone's screens are untouched. NOT PROVEN here: the signed archive
  and widget.sh both need approval this run cannot give, so the proof is
  the job's ship step (the nightly chintan.yml turns green with it), and
  the widget standing on a page is still the simulator's SpringBoard fault
  of sprint 49. No walk, nothing moved. No new door.

- 2026-09-28 · sprint 49 (71c8351, and the commit carrying this line): the
  widget's look, chunk Q's open slice. Seen in the gallery (/tmp/see/w1 and
  /tmp/see/w6, dark, real works from the house): the small square lettered with the
  title alone ("A Celebration"), the large edge to edge (Hartley's
  Provincetown, the title in italic, the artist and a gilt year bottom
  right). Nothing wrong seen in either, so the widget is fit for the next
  TestFlight build. NOT SEEN standing on the home screen, and now we know
  why: the simulator's SpringBoard faults in its own drop ripple on every
  "Add Widget" tap (four reports this morning and one from sprint 48), so
  sprint 48's widget never landed on any page. The fault is Apple's
  simulator, not the widget; the eyes now drag the preview out instead,
  which no longer faults but has not placed it yet. The app is untouched:
  the six stills (/tmp/see/0) match sprint 48's. No walk and no hitch
  numbers, since nothing moved. No new door.

- 2026-09-28 · sprint 48 (3a2efbd, d7380d7, and the commit carrying this
  line): the wall on the home screen, chunk Q. Step one of the steer was
  already done and CONFIRMED in sprint 47, so this sprint builds the widget.
  chintan now has a widget, "The wall", in large, medium and small. It hangs
  one fresh work from the house's own loop for its frame (`GET
  /v1/wall/next?frame=`, already served by the house, no new door) edge to
  edge, lettered bottom right as the house's word says. It turns about
  every twenty minutes and each time the app opens, and keeps the last
  picture when the house is out of reach. A tap opens chintan on the
  painting alone. Seen in the simulator's widget gallery (/tmp/see/3, dark),
  real works from the house: large, A View of Mount Vernon in its mirrored
  ground, lettered basic; medium, Bloemaert's Head of an Old Man whole
  between its reflections; small, Catlin's Indians and Horses in the
  Forest. The small showed the artist line in its first look; it now
  letters the title alone, built but not yet seen (the gallery showed a
  snapshot kept from before). NOT SEEN standing on the home screen: the
  eyes place it, but it lands off the first page. The phone's screens are
  untouched (/tmp/see/1 matches /tmp/see/0). The Mac wall still builds and
  carries no widget, its entitlements unchanged. No walk, since nothing in
  the app moved. For the next TestFlight: a second bundle id and an App
  Group to sign (chunk Q, Left (c)).

- 2026-09-27 · sprint 47 (f4a00cd, 34c9d47, and the commit carrying this
  line): the Mac wall stays open again, and a click steps it round (his
  18:18 word). The crash was not in the Swift. The reports at 18:11, 18:12
  and 18:13 all say SIGKILL, Code Signature Invalid, Launch Constraint
  Violation, at dyld_start, on the DerivedData copy, and the system log
  shows each refused spawn carrying a LaunchServices SpawnConstraint. Xcode
  registers a build with LaunchServices, and then wall.sh renamed it
  "chintan dev" and re-signed it in place, so its code hash no longer
  matched the registration. That copy shares the bundle id with the one
  in Applications, so a click on chintan could land on it and be killed.
  Mended: nothing is edited or re-signed after the build, each copy is
  registered again after it changes, the dev copy is unregistered once
  his is installed, and /Applications/Chintan.app is replaced only after a
  look with every photograph CONFIRMED. Then the installed copy is opened
  and must itself be seen standing, or the old copy is put back.
  `see.sh --wall --sign` prints both signatures, the crash reports, the
  registrations and the system's launch lines. A click on the painting
  alone now steps: bare, basic label, detailed label, the wall again (the
  app back), each with the smooth fade. The house's `label` word picks the
  opening step, and clicks rule until the next open. The label letters at
  the Linux wall's scale (title 14, the rest 10 per 1080 of height, a 3.5
  percent margin), over a slightly deeper shade. Seen CONFIRMED on yantar
  (/tmp/see/3, full screen in 1 to 2 s every time): the wall with Catlin's
  Athapasca Chief; the click round in order (wall-step off, basic,
  detailed, wall); the open on the house's word (detailed); a turn of the
  house's loop to the Mewar night hunt, lettered in detail; then the
  installed copy opened from Applications, standing. INSTALLED. The phone
  is untouched (/tmp/see/4 matches /tmp/see/0). No walk and no hitch
  numbers, since nothing on the phone moved. No new door.

- 2026-09-27 · sprint 46 (7b8146e, and the commit carrying this line): the
  Mac wall runs the whole collection, lettered as the house says (the
  house's 17:41 and 18:05 steer). Each turn of the wall now asks the house
  for one fresh work (`GET /v1/wall/next`) and hangs it with the same 2.6 s
  crossfade. That goes for the Turn Every timer and for a swipe forward
  past the newest work. The last six works stay on the Mac, so a swipe back
  finds them and the wall reopens on the last one, even with the house away.
  The wide shelf is only the fallback when the house does not answer. The
  label follows the record's `label` word, and a change shows at the next
  turn with no restart. With `off` there is no label and no shade. With
  `basic` there is the title in italic, then the artist and the year in
  gilt on one small line. With `detailed` there is the title, the artist,
  the year in gilt, the medium, the credit and the museum (when the credit
  does not already name it), bone over a larger shade and wrapped under 42
  percent of the wall. Home's foot keeps the same room, unseen. A work from
  the shelf takes the word of the last one hung, basic before any. The
  phone is untouched: all six stills match (/tmp/see/3). NOT SEEN on the
  Mac. At 18:12 all three opens failed at spawn ("Launchd job spawn
  failed", POSIX 162) and the photographs showed HEY. The dev copy's
  re-sign verifies clean, so the eyes now open /Applications/Chintan.app,
  the copy he opens, and print any re-sign or signature failure. Two
  later tries found yantar in use (touched 221 s and 4 s before). The new
  build is in /Applications. The first look (each lettering through
  `--letters`, one turn through the house's loop) is the next job. No walk
  and no hitch numbers, since nothing on the phone moved. No new door:
  `/v1/wall/next` is live.

- 2026-09-27 · sprint 45 (cbfe4bd, and the commit carrying this line): the
  Mac wall's label holds still, and the wall hangs wide works (the house's
  13:14 steer, d and f). The label in the bottom right is now one view over
  the wall and the painting alone alike. A click that puts the wall away
  leaves the title, artist, year and credit where they stood, at the same
  size, and only the date, the things and the rings go. Home's foot keeps
  the label's room unseen, so its hairline stands above the label and never
  runs through it. The wall no longer has a "next" under the label, since
  it turns itself. The Mac asks `GET /v1/paintings?frame=wall` first and
  hangs the phone's shelf only when that comes back empty or 404. Seen on
  yantar (/tmp/see/1, the wall filling every photograph): the Bhagavata
  Purana page (Shankachura, Bikaner) on the wall and then alone, its label
  in the same place in both (the title at y 1125, the credit at 1204, the
  right edge at 1952 of 2000). After the turn, Caillebotte's Paris Street;
  Rainy Day hung with its label in the same corner. The phone's today is
  still the court ladies, so the wide shelf answered. The phone is
  untouched: all six stills match (/tmp/see/0). The eyes still called every
  photograph NO WINDOW while the wall filled it. The runner seems not to be
  allowed into the wall's sandbox container, so the wall now also prints
  each change of its window state to standard output, and wall.sh reads it
  through `open --stdout`. That fix was built but not seen: yantar was
  touched 41 and 56 s before the two later tries. So there is still no
  CONFIRMED photograph, no timed full screen turn and no frame inside the
  crossfade; those are the next look's first job. No walk (nothing on the
  phone moved), no hitch numbers. No new door; `?frame=wall` is already
  served.

- 2026-09-27 · sprint 44 (1b5adbc, e09a120): the Mac wall turns (the house's
  12:36 steer). The wall now moves through the day's set by itself, every 15
  minutes. A Wall menu in the menu bar (Turn Every: 5 Minutes, 15, 30, 1
  Hour) changes that, and a swipe by hand starts the wait again. Each turn is
  a slow crossfade of 2.6 s: the new picture comes up over the old one, which
  stays whole underneath, so nothing dips to black and nothing slides. With
  the painting alone, the label stays in the bottom right corner (title in
  italic, artist, year in gilt, credit), small, over a short corner shade,
  and changes with the painting at the same pace. The phone is untouched:
  all six stills are the same as before (/tmp/see/1). Seen on yantar at about
  12:55 (/tmp/see/2, the wall in full screen in every photograph): Lady in
  Black alone with its label in the corner, then Cezanne's Vase of Tulips
  after the wall turned on its own with `--turn 30`, the label following it.
  Not seen: a frame in the middle of the crossfade. The window check took 60
  s to give up, so every "turn" photograph came after the fade. Those
  photographs were marked NO WINDOW although the wall filled them. Asked for
  "Chintan", System Events finds nothing from the runner's session, and so
  does the window server's list, which came back empty. The wall now reports
  its own window state (e09a120), but that fix has not been seen, because
  yantar was in use for the rest of the run (touched 64 to 420 s before each
  of three tries). So the full screen time on the 2018 Mac is still not
  measured; it is the first thing the next look prints. No walk (no touch on
  the phone moved), no hitch numbers. No new door.

- 2026-09-27 · the house's look at sprint 43 (12:15 to 12:32). The sprint's
  "Mac photos" held HEY and iPhone Mirroring, not the wall: run as a bare
  binary from the runner's context the app came up with no window on the
  screen, and the eyes did not notice. wall.sh now opens the app through
  LaunchServices (`open`) and prints NO WINDOW when System Events sees none
  before the photograph; wall.yml (new) lets the house dispatch the look,
  with `wait` and `idle` inputs. At 12:32, 30 s after launch, the wall stood
  as a window over yantar's desk with the court ladies in their landscape
  cut and the painting alone on `--open alone`; it had not yet gone full
  screen, so the next slice measures how long the full-screen turn takes on
  the 2018 Intel Mac and waits for it. The build is in /Applications on
  yantar as Chintan.app.

- 2026-09-27 · sprint 43 (2136afa): the Mac wall (O, its first slice).
  chintan now builds for the Mac through Catalyst (Mac idiom, not Designed
  for iPad) and builds green on yantar. Opened, it goes full screen by itself,
  with no title bar, menu bar or Dock, and hangs the day's painting in the
  house's landscape cut: today the court ladies whole at the screen's height,
  with softened copies either side. The Mac asks for `.wall.jpg` and falls
  back to the phone's cut on a 404. A click on the bare picture leaves the
  painting alone in full colour, as on the phone (seen: `wall`,
  `wall-alone`). The Mac shows Home only, with no bar. The phone's senses
  (Where, the phone's word, Health, Motion, MetricKit, the wakes, the app
  Shortcut's word) never start on the Mac, and Settings has no senses
  there, so the Mac never posts to /v1/location, /v1/phone, /v1/health,
  /v1/motion or /v1/metrics. The Mac has its own entitlements: a sandbox
  with the network, no HealthKit. One change the phone shares: Home's date,
  things and rings no longer wait for the whole shelf of pictures to come
  down (the Mac's first open, a wall cut made per painting, showed the
  date alone for seconds). The phone re-seen after the split, both modes:
  Home, the Board, the Study, the painting alone and back, Settings with its
  senses; all unchanged. A look on the Mac with the lettering a size up was
  not taken: the maintainer was at yantar, and the wall is not opened over
  him (the guard added then). The walk was not run; no touch on the phone
  moved. No new door.

- 2026-09-27 · sprint 42 (cbd4623, a1b637a): the keep line leaves the
  painting (the house's steer). After a hold on the painting alone, the
  answer ("Kept, in the baithak" in gilt, the house's refusals in saffron)
  is lettered in the screen's foot below the work, over a short shade, in
  the strip the home indicator lives in; before, it stood on a mount over
  the court ladies' feet. The indicator steps away while the painting
  stands alone; a touch brings it back, so the line sits in the top of the
  foot, clear of it (look 2, from the walk's shot). Seen in both modes
  (`jharokha@alone-kept`, `jharokha@alone-keep`, `jharokha@alone-back`;
  Home, the Board and the Study unchanged). The walk now films the alone
  view by real touches: a swipe left crossfades to tomorrow's Rubens in
  about 250 ms, a swipe right back to today's, and the hold's line rises
  a second after the press (sheets alone-turn-on, alone-turn-back,
  alone-hold; shots home-alone-on, -returned, -kept). The walk's hold is
  staged (`--keep-staged`), so the walk still sends the house nothing.
  Hitches, test hand, one run (ms/s): reveal 28.2, first visits 34.6, tabs
  50.2, swipe 33.4, board scroll 28.3, study scroll 10.1; no hand, tabs
  7.8, neighbours 0.0, rest 0.0. Audit 20 findings, the same set as sprint
  37. No new door; sprint 41's `POST /v1/keep` still wanted.

- 2026-09-27 · sprint 41 (33f73e3): the keep gesture (E, its last slice,
  app side). With the painting alone, a press and hold keeps the work: the
  house is asked to file it in the vault's baithak, and a small line on a
  smoked mount rises at the painting's foot, "Kept, in the baithak" in gilt
  with the success tap, or in saffron with a warning tap "The house cannot
  keep it yet" (no door) or "The house is not answering"; it fades after a
  few seconds. A second hold on a kept work says "Already in the baithak"
  and asks nothing. VoiceOver has "Keep this painting" among the painting's
  actions and hears the answer. A tap still brings the wall back, a pinch
  still looks closer. Seen in both modes: the staged yes
  (`jharokha@alone-kept`), the real house's 404 said in saffron
  (`jharokha@alone-keep`; look 2 cut the line from "The house has no door
  for keeping yet", which ran nearly edge to edge), and Home and the bone
  clock unchanged after coming back (`jharokha@alone-back`, `jharokha`).
  The walk was not run; nothing on the pages moved. The door this needs
  (chintan repo): `POST /v1/keep {"id", "title", "artist", "year"}` (id
  always, the rest when the painting has them), filing the work, picture
  and label, in the vault's baithak and answering 200 {"ok": true, "kept":
  "baithak"}, idempotent on id; 404 or 405 until then, which the phone says
  as "cannot keep it yet" and does not remember.

- 2026-09-27 · sprint 40 (bd2dcd6): yesterday's painting one swipe back (E,
  its second slice). The phone now keeps the day before's work when the
  house's shelf moves on; with the painting alone, a swipe to the right
  brings it back whole, a swipe to the left walks on through the days ahead,
  a light tap on each turn and none at either end; VoiceOver turns by
  swiping up or down on the painting. Back on the wall the label reads
  "Yesterday" in small gilt capitals over the title, so he always knows
  whose day he is looking at. Seen in both modes (`jharokha@alone-yesterday`,
  `-back`, new, a yesterday staged by see.sh): the Daumier stands alone,
  then under the wall with its label marked; Home at rest unchanged. The
  walk was not run; the pages' scroll is untouched. The door this wants
  next, for the keep gesture: `POST /v1/keep {"id": painting id}` answering
  200 {"ok": true, "kept": "baithak"} to file the work in the vault; a 404
  means no door yet, and the app would say nothing.

- 2026-09-27 · sprint 39 (5a25c60): the clock mended (the house's steer).
  Back from the painting alone in light mode, the clock came back black on
  Home's dark head and on every page after; it failed only in light mode
  because each time the clock was shown again the system asked the screen
  for its style and got the phone's scheme. Now the clock is the app's:
  light content for the whole app in Info.plist, no screen asked, and
  hidden while the painting stands alone through the app's own switch. Seen
  in both modes: bone at launch, gone over the painting alone, bone again
  after (`jharokha@alone`, `jharokha@alone-back`), and bone on Home, the
  Board, the Study and Settings (whose head is dark in both modes). The
  steer's suspect cleared: medians of three, the same day, 6c882ec's app
  then this one (ms/s): reveal 34.0 then 37.4, first visits 38.2 then 36.3,
  tabs 45.0 then 47.3, swipe 51.3 then 46.0, board scroll 29.1 then 29.6,
  study scroll 8.8 then 7.8; no hand, tabs 10.3 then 7.7, neighbours 0.0 and
  0.0, rest 0.0 and 0.0. Every pair sits inside its own run to run spread,
  so the painting alone and the `\.paintingAlone` binding in the environment
  cost the turns nothing measurable, and nothing was changed for them. A
  rule added: no sprint fires its own TestFlight build while it knows of a
  defect a person would see. No new door.

- 2026-09-27 · sprint 38 (71b48e1, c296cc0): the painting alone (E, its
  first slice). A tap on Home's bare picture, above the day's lines, lets
  the date, the things, the rings, the label, Visitors, the shade, the bar
  and the clock fade away with a soft tap, and the day's work stands whole
  on the screen as the house composed it: seen today, the two court ladies
  with their fireworks in full colour, the grass at their feet, where the
  shade had kept them a brown ghost. A pinch looks closer and springs back
  when let go; a tap anywhere brings the wall back; the pages do not turn
  while the painting stands alone. VoiceOver hears the painting by its title
  with "Double tap to bring the day back." Seen in both modes
  (`jharokha@alone`, `jharokha@alone-back`, new; Home and the Board
  unchanged) and in the walk by real touches: the tap, a pinch to 2.5 times
  (sheet pinch: the faces grow and settle back), the tap back (sheets
  alone, pinch, alone-back; shots home-alone, home-back). A defect this
  sprint did not close: back from the painting alone, the clock is black
  instead of bone until the next opening, legible on the shade but wrong;
  two fixes tried, the next named under E. Hitches, test hand, one run
  (ms/s): reveal 27.9, first visits 40.1, tabs 53.9, swipe 48.5, board
  scroll 32.3, study scroll 7.6; no hand, tabs 5.7, neighbours 0.0, rest
  0.0. Audit 20 findings, the same set as sprint 37. No new door.

- 2026-09-27 · sprint 37 (8a17f96, 6c882ec): the house hears how the app
  runs on his phone, and the walk reaches the word for the house from every
  screen (G's last parts). Metrics.swift subscribes to MetricKit; once a day
  iOS hands the app a day of its own numbers (launch times, hang rate,
  scroll hitches, memory, battery) and each goes to `POST /v1/metrics` as
  {"kind": "metrics", "version": "1.x", "build": "N", "payload": MetricKit's
  own jsonRepresentation}, told like the senses (any 2xx heard, a 4xx other
  than 404/405 dropped, anything else kept in Application Support, at most
  fourteen days, sent on the next opening). Diagnostic payloads (crash and
  hang reports) are left out, so "no crash reporting" stays literally true.
  The door (live 09-23 03:30) should accept that shape and file the payload
  whole; if it wants another, the house says so and the envelope changes in
  one place. Nothing shows on the phone; the resting tabs unchanged in both
  modes. The walk now holds the Board's heading and slides down onto its
  word, and slides from darban's name onto the Study's; both composers rise
  by real touches, a word typed and put away unsent (shots board-word,
  board-word-typed, study-word, study-word-typed; sheets slide-word-board,
  slide-word-study). Hitches, test hand, median of three (ms/s): reveal
  34.9, first visits 29.8, tabs 51.6, swipe 42.8, board scroll 28.7, study
  scroll 4.6; no hand, tabs 5.2, neighbours 0.0, rest 0.0. The board scroll
  with the heading's hold taken off read 26.2, so the hold is not its cost;
  the Board carries eleven things today against ten, and the test hand reads
  every leaf, so a no-hand scroll window comes before any fix. Seen, not
  ours: today's folio (Two Court Ladies with Fireworks) shows its own orange mount and bone page inside
  the mirror, the scan's border untrimmed (the house's composer). No new door.

- 2026-09-26 · sprint 36 (309962c): turning a page is smooth again, the
  Board's held plaque stands alone, and the Study keeps the Board's margin
  (the house's steer). Measured first, back to back, medians of three
  (ms/s), 0eaa531 then 94f4172: tabs with no hand 10.7 then 67.1,
  neighbours (Home and the Board) 0.0 then 46.3, tabs 53.6 then 90.3, swipe
  58.4 then 99.1, first visits 31.6 then 56.9, board scroll 13.6 then 18.8,
  reveal 30.7 then 29.8, study scroll 4.8 then 3.2. Sprint 35's number was
  real. A bisect put it on the Board alone (its 0eaa531 copy: neighbours
  3.6); the heading's `.zIndex(1)` was not it (still 46.8). The cause: the
  held heading's `@GestureState(resetTransaction:)` holds a Transaction that
  SwiftUI cannot compare, so every update of the pager lettered the whole
  board again, spelled-out numbers and all; Home has carried the same since
  sprint 34 (sprint 33's no-hand tabs were 4.8 to 7.5). Now each page is
  `.equatable()`. After, medians of three: tabs with no hand 7.7,
  neighbours 0.0, tabs 47.8, swipe 36.7, first visits 32.8, reveal 30.3,
  study scroll 3.0; board scroll 20.7, still above 0eaa531's, left open.
  Held, the Board's heading now dims the whole board, the shelves step back
  to a ghost, and the plaque (the week in one line, the word for the house)
  hangs from the heading at a leaf's own width and corners, opaque; before,
  it stood at 320 points with the leaf under it reading round its edge.
  The Study's four names and the gear were wider than the page at the
  default text size, pushing the whole study, bubbles and composer, 6
  points past each edge; the gaps are tighter and the names can no longer
  widen the page, so bubbles, composer and names sit on the Board's 16
  point margin. Seen in both modes (board, board@held, board@onword,
  board@word, study, study@held, study@onword; Home unchanged) and in the
  walk by real touches: Home's hold and slide, darban's hold growing its
  plaque. Audit 20 findings, the set sprint 34 read (the Study's four
  unnamed ones are not the new header: the same 20 with its guard taken
  off). No new door.

- 2026-09-26 · sprint 35 (94f4172): a word for the house from every screen,
  and by VoiceOver (G, the word's last parts). On the Board, the heading
  ("Ten things open.") held grows a plaque hanging from it over the shelves:
  the week told in one line ("Two today, one tomorrow, seven later.") and
  under it the framed gilt line, "A word for the house". In the Study, a
  room's name held now ends its plaque in the same line. Slide onto it and
  it fills with gilt and ticks; let go there and the screen's lettering
  steps away and the composer rises over the painting alone, "on the Board"
  or "on the Study", sending `/v1/word` with screen "board" or "study".
  Home's plaque and composer look the same as before; the line and the
  composer are one piece now for all three (WordLine, wordStage). VoiceOver:
  Home's museum label reads as one card, a button whose double tap shows the
  credit; the label, the Board's heading and each room name offer "A word
  for the house" among their actions. Seen in both modes (`board@held`,
  `board@onword`, `board@word`, `study@onword`, `study@word`, all new; the
  resting tabs unchanged), and in the walk by real touches: Home's hold and
  slide still open the word, and darban's hold grows the plaque with its
  line. Look 2 cut a repeat: the Board's plaque had "The board" in gilt
  under the heading saying the same. Audit 16 findings, down from 20, none
  of them a hit area. Hitches, test hand, median of two (ms/s): reveal
  32.8, first visits 49.5, tabs 85.0, swipe 102.3, board scroll 21.4, study
  scroll 9.5; no hand, tabs 68.3, neighbours 46.1, rest 0.0. Tabs with no
  hand read 9.0 in sprint 34; the same run with the new composer staging
  taken off the Board and the Study read 62.9, so the staging is not the
  cause, and a checkout of 0eaa531 to measure the old build needed an
  approval this run could not get. The next sprint should measure 0eaa531
  and 94f4172 back to back before trusting either number. No new door.

- 2026-09-26 · sprint 34 (deb4026, 8265cab): a word for the house, from
  Home (G, the long press "a word for the house"). Held, the museum label's
  plaque now ends in a framed gilt line, "A word for the house". Slide the
  thumb up onto it and it fills with gilt with a selection tick, the way a
  held menu's line is chosen; let go there and the plaque folds, the day's
  lettering steps away, and a one-line composer rises above the keyboard on
  the painting alone: "A word for the house, on Home", the field, Send
  framed beside it, an x to put it away (a tap on the painting does too).
  Sent, it says "The house has it." with the success tap and folds; unheard,
  it says so in saffron ("The house has no door for words yet." or "The
  house is not answering. Are you on the tailnet?") and keeps the words to
  send again. Let go anywhere else and the plaque folds as before; a tap
  still opens the credit. The composer follows the phone's mode (bone in
  light, lamp black in dark). Seen in both modes (`jharokha@onword`,
  `jharokha@word`, new) and by real touches in the walk: the hold, the
  slide, the word typed above the keyboard (shots home-word, home-word-typed;
  sheet slide-word). Look 3 fixed what the walk showed: the keyboard had
  lifted the day's lines over the portrait behind the scrim. Hitches, test
  hand (ms/s): reveal 27.8, first visits 28.6, tabs 48.6, swipe 55.9, board
  scroll 7.1, study scroll 7.6; no hand, tabs 9.0, rest 0.0; single runs,
  noise against sprint 33's. Audit 20 findings, as before; a VoiceOver
  action for the word raised it to 22 (two "hit area too small" on Home),
  so it is left for the next slice. The door, as SPRINT.md's eyes section
  named it (live 09-23 03:30): `POST /v1/word {"screen": "home", "text":
  ...}`, any 2xx is heard, 404 or 405 is "no door yet". No new door.

- 2026-09-26 · sprint 33 (223a2da, 9097f61): the band under Settings' head
  is gone, and a room's name and the museum label open when held (his
  steer, then G slice 2). The pale strip across the sheet under Done was
  the scan's own top edge, not ours. The head is now a dark ground held
  through Done and the title, then dissolving into the picture, so nothing
  cuts the sheet edge to edge. Held in the Study, a room's name turns gilt
  and grows a plaque under the names: the voice in gilt capitals, "not
  home just now" in saffron when it is away, its line from /v1/voices
  ("The door: the day to day, what the house is doing, a quick word."),
  and "Last spoke Tuesday 9:01 PM" or "Nothing said here yet."; hawa's
  says "Said here, gone." A tap still opens the room; a hold does not.
  Held on Home, the label grows the whole wall card on a plaque standing
  on the hairline: the year in gilt, the title in the serif, the artist and
  who they were, and the credit under a gilt rule, while the small label
  steps back. Both give the soft tap and fold back on letting go.
  The walk had not held a ring or the label since 09-24: an identifier on
  Home's foot renamed everything under it "foot". It is gone, so the walk
  holds them again and the reveal hitch line is back; it now holds darban's
  name too. VoiceOver still hears each name as a button, with the line as
  its hint. Seen in both modes (`see.sh OUT study@held jharokha@label
  settings@on`, the first two new) and on film (sheets hold-label,
  hold-room). Hitches before and after, test hand (ms/s): reveal
  none then 29.1, first visits 36.1 then 33.9, tabs 53.5 then 45.6, swipe 65.0
  then 27.5, board scroll 27.1 then 10.8, study scroll 16.9 then 1.8; no
  hand, tabs 4.8 then 7.5, rest 0.0. Single runs on the Mac, so read them
  as noise, not a gain. Audit 20 findings before and after (a look mid-sprint
  had 36: the names, no longer Buttons, read as partly fixed in size; fixed
  in 9097f61). Not ours to fix: the same scan's bottom edge shows as a pale
  line at the plaques' sides low on Settings and under Home's status bar.
  The house should trim the Khan Dauran folio's border (the Met's Shah
  Jahan Album scans carry it) when composing. No new door.

- 2026-09-26 · sprint 32 (f41c386): Settings stands on the painting and
  its actions look like things to press (F, his steer of 09-24). The sheet
  now hangs on the day's painting, the same picture as the tabs, with a
  shade at its head and foot: Done in gilt and the serif title lettered on
  the art, "The senses" in bone, each room named in gilt small capitals on
  a smoked mount (as the Board's shelves) and its words on a plaque, bone
  in light and lamp black in dark, the picture seen between the rooms.
  Every action (Save, Is it home?, Tell the house, Stop telling, Open
  Shortcuts, Ask Health) is a framed label: small serif capitals in a 1 pt
  gilt frame, square cornered like a wall label, no pill, a stop in quiet
  ink; it darkens and settles under the thumb and gives the selection tick.
  Two actions stand one under the other when the words are too large to
  share a line. And a defect seen at the largest text: Done and the title
  ran into each other ("DonSettings"); the head now holds at the system
  bar's largest size. Seen in both modes at the top (`settings@on`), on the
  senses on and off (`settings@senses`, `settings@quiet`), at the foot
  (`settings@move`, `settings@apps`) and at the largest text (`see.sh
  --large ... settings@on`, `settings@quiet`); Home, the Board and the Study
  unchanged. No hitch numbers (a sheet over the app; nothing that moves
  between tabs was touched). No new door.

- 2026-09-26 · sprint 31 (7e474c8, 4865236): builds reach the phone again,
  and the house can hear which app he opens (the steer first, then N slice
  5's last part). Every ship since the Health slice (09-25 10:44) failed App
  Store Connect validation for a missing NSHealthUpdateUsageDescription. The
  app already asked Health for reading only (`toShare: []`, no write types,
  the entitlement's access list empty); Apple wants the key whenever
  HealthKit is linked, so Info.plist now says "chintan never writes to
  Health. It only reads your totals so the house can hear them." (7e474c8).
  Not confirmed from this run: ship.sh needs an approval this unattended
  hand could not get, so the job's own ship after this sprint is the first
  test; if it fails again, its export log names the next missing key. Then
  (4865236): Shortcuts carries "Tell the house an app opened" (an App
  Intent, its app a text parameter, run without opening chintan), which
  says the phone's word with {"event": "app", "app": NAME, "source":
  "shortcut"} through PhoneWord, and nothing when the phone's word is
  stopped; the intent is in the build's App Intents metadata. Settings
  offers it once, a room "Which app you open" under When you are on the
  phone while that is on: Open Shortcuts, and a note saying how (Automation,
  App, Is Opened, Run Immediately). Seen in both modes (`settings@senses`,
  `settings@quiet`, and `settings@apps`, new: opened on the room); Home
  unchanged. No hitch numbers (nothing that moves was touched). No new door:
  /v1/phone takes "app" words as its contract already says; the house's
  desk should read them as "on the phone, in NAME".

- 2026-09-25 · sprint 30 (4720131): the fourth voice, hawa, kept nowhere
  (his steer of 13:44). The Study's header names four rooms, hawa after
  yaar, in the same type; the names now slide under the thumb from x large
  (four would crowd the gear there), not xx large. hawa's words live in
  memory alone: no conversation-hawa.json, nothing loaded, and no line in
  waiting.json; a reply still out is asked after while the room is open and
  let go (the wait cancelled, a late answer dropped) when the app goes to
  the background or the Study is left, and the room is empty on return.
  Its empty room says at its head "Said here, gone. The house keeps
  nothing from this room." and nothing else; composer and bubbles as the
  other rooms. The shade under an empty room's line was a radial pool cut
  square by its frame (a hard edge across the sky, seen in look 1); it now
  fades inside its bounds, in every room. Seen in both modes (`see.sh OUT
  study@hawa`, new: the empty room, a word said on launch with `--say`, the
  app put behind the phone's Settings and brought back, then chintan's
  room): four names; hawa empty with its line; back from Settings (the
  "Settings" breadcrumb shows the same process, not a relaunch) the room
  empty again, chintan's history whole; Application Support holds only
  conversation.json. Not seen: an answer in hawa's room. The house door
  refused every connection through the run (the door, connection refused,
  six tries), so the word showed "The house is not answering." with Try
  again, honestly; the first answered word is his. No hitch numbers
  (nothing that moves was changed). No new door needed.
- 2026-09-25 · sprint 30 (ca4ef8f, 8335e8d): the phone tells the house
  while it rests, and Settings keeps its head (N, slice 5, the wakes; F's
  scroll defect). The app now asks iOS for wakes of its own beside the
  ones a move or Health gives it: an app refresh (`Prabhchintan.Chintan.
  refresh`, half an hour after the last at the soonest, when iOS judges)
  and a nightly processing run (`Prabhchintan.Chintan.fold`, from 02:00,
  on the charger with a network), both asked at launch and each time the
  app is put away. Each says the phone's "wake" word, drains Motion (a
  wake waits for a drain already going rather than starting a second),
  then Health with the wake's own time: 25 s for a refresh, eight minutes
  a night, so a year's first backlog can go in one night instead of 22 s
  a wake; cut short by iOS, the task ends at once and every sense keeps
  its place. A locked phone keeps Health closed, so a night run while
  locked tells the word and the motion, and Health waits for the next.
  Info.plist carries UIBackgroundModes fetch and processing and the two
  identifiers. The notes say it: "and now and then while it rests" on
  When you are on the phone, How you move, and the motion prompt. And
  Settings, scrolled, no longer runs its wall through Done and the title:
  the sheet draws its own head on the ground above the scroll (the serif
  title, Done at the wall's margin), no navigation bar. Seen in both modes
  at the top (`settings@on`), opened on the senses and at the foot
  (`settings@senses`, `settings@move`, `settings@quiet`); Home, the Board
  and the Study unchanged. No hitch numbers (nothing that moves was
  touched). No new door: /v1/phone, /v1/motion and /v1/health take a
  wake's posts as they are; the house's desk may now see "wake" words with
  no foreground around them, a few a day.

- 2026-09-25 · sprint 29 (6d80fc9): the phone tells the house where he
  stays (N, slice 4, visits on Where). With location allowed always, the
  phone watches its visits (CLVisit, near free) beside the significant
  changes, and tells `POST /v1/location` each place he stays twice: on
  coming {"lat", "lon", "acc", "at", "kind": "visit", "arrived"} and on
  leaving with "departed" and "dwell" (seconds) added, "at" the leaving.
  A visit the house did not hear waits in memory only (never on disk, so
  "the phone keeps nothing but the word" stays true) and goes ahead of the
  next fix or visit; Stop telling stops the visits and drops what waits.
  While-open permission gives no visits, as Apple rules. The Where leaf
  now reads "The house hears a few times a day, and each place you stay."
  and its note before he says yes is a line shorter and names the stays;
  the always prompt says "and each place you stay" too. Seen in both
  modes, on (`settings@senses`) and off (`settings@quiet`); Home, the
  Board and the Study unchanged. No hitch numbers (nothing that moves was
  touched). The door needed from the house: `/v1/location` should read
  "kind": "visit" (absent means a plain fix, as now), file arrivals and
  leavings as stays keyed by "arrived", the leaving replacing the arrival,
  and may use the dwell to learn places faster than the hours alone; it
  should keep answering {"place"} for a visit as for a fix. A house that
  ignores the new keys files each visit as a fix, which is harmless. The
  simulator never posts, so the first visits come from his phone.

- 2026-09-25 · sprint 28 (42a75ff): the phone tells the house how he moves
  (N, slice 3, CoreMotion). Settings gains "How you move", last under The
  senses: Tell the house asks the phone's Motion and Fitness once (never at
  launch); then Heard with its hour in gilt, or "The house has not heard how
  you move yet.", or "Motion is off for chintan in the phone's Settings."
  with Open the phone's Settings; Stop telling in quiet ink. What travels to
  `POST /v1/motion` {"segments": [...]}, 2,000 a post: the phone's motion
  history since the last segment the house had (seven days back the first
  time), folded on the phone: a change starts a segment only when the phone
  is at least medium sure and knows the kind (a low or unknown reading
  carries the one before on), so a walk is one segment, not forty readings;
  start, end, activity (stationary, walking, running, cycling, automotive),
  confidence the highest seen; walks and runs carry the pedometer's steps,
  distance (m) and floors. The segment still going is kept back and goes
  once it ends. Sent on opening the app (at most every 15 minutes) and on
  every wake a move or Health earns. The phone's word gains "motion" (the
  last kind seen in ten minutes) once this is on; its note says so in
  fewer words. Info.plist carries NSMotionUsageDescription in the same
  voice. The eyes: `see.sh OUT settings@move` (every sense on, opened at
  the foot) and `settings@still` (off, there). Seen in both modes, both
  states, whole and in step with the rooms above; Home, the Board and the
  Study unchanged. Seen and not fixed (older than this sprint, now hit by
  anyone scrolling to the new room): scrolled, Settings' text runs through
  Done and the title; two tries dropped, written into F. No hitch numbers
  (nothing that moves was touched). No new door: `/v1/motion` is N's
  contract, live since 09-24 evening; a 404 keeps the place for later. The
  simulator has no motion and never posts, so the first segments come from
  his phone.

- 2026-09-25 · sprint 27 (3660ff9): the phone tells the house how he is (N,
  slice 2, HealthKit). Settings gathers its three senses under "The senses",
  a serif heading, and adds "How you are": Tell the house asks Health for
  the read set once (never at launch); then Heard with its hour in gilt, or
  "The house has not heard from Health yet.", Stop telling in quiet ink, and
  Ask Health only when Health says there is a type it has not been asked
  about. The note says what goes and that what Health lets it read is his to
  change in the Health app. What travels to `POST /v1/health`, at most 2,000
  rows a post: steps, walking and cycling distance, flights, active and
  resting energy, exercise and stand minutes and daylight as Health's own
  totals by the hour (a watch and a phone counted once), meta {"fold":
  "sum"}; the heart rate by five minutes, value the mean, meta {"fold":
  "mean", "min", "max"}; a year back the first time, a window at a time.
  Everything else from an anchor, so nothing travels twice: resting and
  walking heart, HRV, one minute recovery, VO2 max, breathing, oxygen, wrist
  temperature, weight and body fat, sound and headphone exposure, steadiness
  and the gait set, glucose and blood pressure if ever written; sleep (value
  minutes, meta {"stage": inBed|awake|core|deep|rem|asleep}), mindful
  minutes, the watch's high, low and irregular heart and low fitness alerts
  (minutes); workouts as "HKWorkoutTypeIdentifier" (minutes, meta
  {"activity", "energy" kcal, "distance" m}). Health wakes the app hourly per
  type (observer queries, background delivery); a wake says its "wake" word
  first, drains for 22 seconds, and a locked phone waits for the next. A 404
  is now a missing door, kept for later, never a refusal (both senses), so a
  door not there yet cannot cost the history. Seen in both modes: the senses
  on (`see.sh ... settings@senses`) and off (`settings@quiet`); Home, the
  Board and the Study unchanged. No hitch numbers (nothing that moves was
  touched). The door needed from the house: `/v1/health` should keep one row
  per (type, start, end) for rows whose meta has "fold", the last one sent
  winning, since the open six hours are sent again as they fill; unfolded
  rows are never sent twice and can simply be filed. The first archive
  carries the HealthKit entitlements; cloud signing should add the
  capability to the App ID, and if ship.sh refuses, it is his hands once on
  the developer site.

- 2026-09-25 · sprint 26 (0a04e54): Home reads as one label, and the phone
  names things the house's way (I, on his word at 08:29 and 08:52). The date
  now sits as close over the first thing as the things sit over one another
  (they were 40 points apart, the date further still), a weight lighter
  (medium, not semibold), so the date and the list read as one museum label.
  Held, the plaque lifts clear of the first line and the date steps aside,
  since the plaque names the day itself; first look had the date's lower
  half showing under the plaque. The phone's own cut, used only when the
  house is away, follows the house's rule: the noun of the thing, one to
  four words, the deed after it only when the noun alone says nothing, the
  day and the hour never inside the name; a word hour ("evening") stands
  apart like a clock time. Seen with the house's titles set aside
  (`see.sh ... jharokha@cut`): Dentist call · evening, Piano lesson 3 of 3
  8:30 AM (the house says Piano lesson), Oil change 1:30 PM, Parking permit
  10:10 AM. An empty day (`jharokha@empty`) is the date alone above the
  foot. At the largest text the painting's label ran most of the screen
  and pushed the things out of the wall; it now stops growing where the
  rings do, and a held thing's why keeps to five lines there. Left (I): at
  the accessibility sizes the hour should stand under its title, and the
  held plaque rises under Visitors. The Board is unchanged, the house's
  titles as before. Seen in both modes at rest, empty, held, the Board, and
  at the largest text. No hitch numbers (nothing that moves was touched). No
  new door.

- 2026-09-25 · by hand from the study, no sprint (chintan, 08:29 and 08:52,
  his word with two screenshots): Home's sentence ("2 raised this morning at
  home.", then "..., out.") is gone entirely; the date alone leads the wall, a
  size up in the serif and small capitals, then today's things, and nothing
  under the date when there is nothing today. The things a size down (body,
  was title3; "the action font could be smaller a bit"). The titles are the
  house's now: `/v1/titles` is live and the phone already preferred it, so the
  wall reads Dentist call, Piano lesson 8:30 AM, Oil change 1:30 PM, Parking
  permit 10:10 AM ("much better"). Left for the next sprint: the phone's own
  fallback cut tightened the same way for a house that is away.

- 2026-09-25 · sprint 25 (d1748c1): the phone names its wifi, so the house
  knows when he is home (N, slice 1b, on his word at 19:23). Slice 1b went
  into N's roadmap as he gave it. Then built: the target now carries the
  Access WiFi Information entitlement (Chintan.entitlements, the first
  entitlements file the app has had), and each phone word asks
  NEHotspotNetwork for the wifi's name and sends it as "ssid" on
  `POST /v1/phone`. Apple gives the name only once location is allowed, so
  until Where you are is granted the key is left out and the word is as it
  was. Words are now put together one after another, so the name is asked
  fresh each time and the order holds. A move that wakes the app sends its
  "wake" word first and its fix to `/v1/location` after, so the house reads
  each fix beside the network it came from and can pin home from a fix sent
  on the home wifi. The notes on Where you are ("and names the wifi it is
  on, so the house knows when you are home") and When you are on the phone
  ("with Where you are on, the wifi's name too"), and the When In Use
  string, say so and stay literally true. Seen in both modes, at rest and
  with the senses on: only the notes changed, both whole. The tabs build and
  photograph unchanged. No hitch numbers (nothing that moves was touched).
  The simulator never posts and has no wifi name, so the first ssid comes
  from his phone. No new door: "ssid" is one more optional key on the
  `/v1/phone` contract, which the house reads already (desk.py).

- 2026-09-24 · sprint 24 (7fd188a, 34f7480): the senses begin, and the
  phone tells the house when he is on it. First chunk N went into the
  roadmap as his word at the door gave it (after M, before F). Then its
  slice 1: each time chintan comes to the front or is put away, each time a
  move wakes it in the background ("wake"), and each lock or unlock it is
  awake for, the phone posts `POST /v1/phone` {"event", "at", "unlocked",
  "battery" (two places), "charging", "lowPower", "thermal", "network"
  (left out until the path first answers, a moment after launch), "audio"
  (headphones for wired, A2DP, HFP or LE; speaker for anything else that
  plays; none), "source": "app"}. A glance at the notification centre is
  not a new word (the same event twice running is said once). A word the
  house did not hear waits in UserDefaults, 200 at most and a day at most,
  and goes with the next; a 4xx is let go, never sent again. Posted under
  beginBackgroundTask so the word on being put away gets out. It needs no
  permission, so it is on from the first launch; Settings gains "When you
  are on the phone" under "Where you are": "Heard" in the serif with its
  hour in gilt, set as "At home" is, or "The house has not heard from the
  phone yet." in italic, Stop telling in quiet ink, and a note that says
  what is told and that the phone keeps a word only until the house has it.
  The first look had the hour as a long italic sentence and the note only
  the promise; since the room is on without his ever pressing Tell, the
  note now always says what is told. At the largest text "At home" broke
  as "At / home" beside its hour (there since sprint 20); both rooms now
  share one heard line whose hour stands under the words at the
  accessibility sizes, seen whole. Seen in both modes at rest and on
  (`settings@on` now stages the phone's heard hour too), at the largest
  text, and Home, the Board and the Study unchanged. The simulator's eyes
  never post, so no word reached the house from this run; the first real
  one comes from his phone once this build is on it. No hitch numbers
  (nothing that moves was touched). No new door: `/v1/phone` is the
  contract written in N, live on the house since this evening; the app
  counts any 2xx as heard and does not read "filed".

- 2026-09-24 · sprint 23 (b28e239): a word left waiting is taken up
  again. Before, a word to any voice whose app was put away or closed
  mid-wait came back as "The house did not answer." even when the house
  had answered, and Try again sent it twice. Now every word goes with an
  id of the phone's own making, kept on the device (waiting.json beside
  the conversations, one per room, let go after a day) and replaced by
  the house's own id the moment a 202 names one. When the study opens or
  the app comes back to the front, a room with a word still waiting
  thinks on it again ("darban is thinking") and asks `GET /v1/say/ID`
  until the reply lands in its place; a wait cut short in flight (the
  line dropped, the app put away) is taken up the same way. A house that
  does not know the id (any answer but 200 or 202) lets it go, and the
  word reads as unanswered with Try again, as before; the house out of
  reach keeps the wait for next time and says so. A house that refuses
  the phone's id with a 400 is asked again without it. Seen in both modes
  with `see.sh OUT study@waiting` (new: darban's room staged on the
  simulator only with a word three minutes old and an id the house never
  gave, photographed at 1.5 s and 6 s, the room put back after, and the
  app's waiting file kept beside the pictures): the house answered the
  unknown id with a no at once, both shots read "The house did not
  answer." with Try again, and the kept file was `{}`, so the wait was
  taken up and let go as meant. The resumed thinking state itself was not
  photographed (it needs a word the house is really thinking on; none was
  sent). Chintan's room and the other tabs unchanged. No hitch numbers
  (nothing that moves was touched). The door needed from the house: `POST
  /v1/say {"text", "to", "id"}` where id is the phone's (a UUID string):
  when present and not in use, the house keys the word's reply by it, so
  `GET /v1/say/ID` answers 200 {"reply": ...} once done, 202 while
  thinking, 404 when it never heard the word; replies kept at least a
  day. Without it, a word whose app closed before the house's 202 still
  reads as unanswered (the 202's own id is kept today).

- 2026-09-24 · by the house, on his word at 05:04 (the TestFlight card with
  the saffron jharokha: an icon as classy as the app, his concept kept, the
  colours re-cut, and a different work of art in it on every build). Chunk
  M built as it says: painting.py `icon` composes 1024 square, lamp black,
  the arch in gilt (frame and sill), the work through the opening cropped
  to 86 percent of its width and high, where a face sits; `ghar painting
  icon [--seed S | --id ID] [--out P]`; the door `/v1/icon.png?seed=B`;
  ship.sh fetches it with the build number as the seed, so one build has
  one work and the next another, and keeps the checked-in icon when the
  house does not answer; both ship steps carry CHINTAN_HOUSE. Seen on a
  contact sheet of six (Velázquez, El Greco, a Kangra nayika, a Mandi lady
  with doves, the British officer, Shirlaw) in the phone's rounded square
  on a dark ground, sent to him. The checked-in icon is the Velázquez.
- 2026-09-24 · sprint 22 (b1470bb): the study tells the hour, and a word
  that went unanswered says so. Each run of the conversation carries its
  day and time in gilt small capitals on a small mount, centred over the
  first word, and again wherever an hour has passed or the day has turned
  ("Today 4:54 AM", "Yesterday 9:10 PM", "Tuesday 9:01 PM", then "Sep 12
  7:41 PM" past a week). A word of his with nothing after it, and the
  house not thinking on it, is unanswered: under it, on a mount at the
  right, "The house did not answer." in italic (or the plain reason, "The
  house is not answering. Are you on the tailnet?", "No house address
  yet. Add it in Settings.") and Try again in gilt small capitals in a
  square hairline frame, which sends the same word once more where it
  stands, no copy of it added. It is read from the conversation itself, so
  it holds after the app was closed mid-wait. The old wifi line over the
  composer is gone. Seen in both modes: chintan's room ("Tuesday 9:01 PM"
  over the sample), darban's staged on the simulator only with a word
  answered two hours ago and one unanswered (two stamps, the mark). At the
  largest text the first look broke "Try again" mid-word ("AGAI / N");
  now at the accessibility sizes the button stands under the words, whole.
  Retry was not tapped against the real house (it would send darban a
  real word). The hitch numbers, before then after, same machine, same
  hour, median of three (ms/s): study scroll 4.7 to 6.2 (runs 4.7 7.7 1.8,
  then 4.9 7.9 6.2, within the meter's spread, under 10); untouched, board
  scroll 14.9 to 13.8, tabs 30.8 to 33.6, swipe 19.6 to 19.4, first visits
  35.0 to 41.5, no hand 6.5 to 7.8. The Mac read higher than sprint 21 on
  every line today (first visits 23.8 then), so read these against each
  other, not against the older lines. No new door. Seen and not the app's:
  the house's Adoration of the Christ Child still carries a hard line near
  the top and a dark band from about three quarters down (sprint 21's
  note, K's refit, the house's to check).

- 2026-09-24 · by the house, on his word at 04:46 (a photo of Home with the
  day's lines circled and an arrow down: "This could move down"; and the
  House tab: "remove"). The lines: sprint 21's patch had meant them lower,
  and its NOTE said the pictures showed them lower, but its own Home shot
  (and his phone) had them hanging mid-painting with a third of the wall
  empty beneath: the scroll's content was a frame with a minimum height and
  no alignment, so SwiftUI centred the day inside it. Now the frame is
  aligned to its foot and the day stands just above the hairline, the
  painting whole above it. A slip of the eyes, in the house's ledger. The
  House tab: cut whole (the case, the view, the Household door in the
  client, the project file, the walk's and see.sh's tab lists); chunk D
  closed as CUT. Committed from chintan on the study line and shipped by
  hand through the chintan job on yantar, no sprint.

- 2026-09-24 · sprint 21 (813d73c, 45752e2): the stall on a turn found,
  and the House opens. The hitches first, on the steer. The frame log
  showed the cost was not in the slide: every change of page, tap or
  swipe, lost one frame of 20 to 40 ms at the moment it began, then slid
  clean. Taking suspects out one build at a time (Instruments needs a
  permission this run cannot give): the haptic, no; the bar, no; empty
  pages, gone; the Board alone and Home alone, clean; the Study alone,
  the whole stall, even on a turn from Home to the Board far from it. In
  the Study, the header and the composer: the three rooms sat in a
  ViewThatFits, which laid them out twice on every turn of any page. Now
  they are measured only at the large text sizes (seen: unchanged at
  normal size, and still sliding under the thumb at the largest); the
  composer's growing field costs a little and stays. The meter grew a
  second reading: `walk.sh --hitches OUT [RUNS]` runs the hitches alone
  RUNS times and prints the median, and after the test's walk the app,
  launched plainly with `--self-walk`, turns its own pages as a tap does,
  with no test hand reading its accessibility tree (hiding that tree's
  pages from the hand sent every number up, the scrolls to about 32:
  the hand's reading is a large share of the old numbers, and a phone
  never pays it). Before then after, median of three (ms/s): swipe 57.3
  to 11.4, tabs 40.5 to 27.2, first visits 34.5 to 23.8, reveal 36.2 to
  34.5, board scroll 11.8 to 12.0, study scroll 3.1 to 3.1; with no hand,
  tabs 37.4 to 7.7 and Home to the Board 25.4 to 0.0, resting 0.0. Then
  the House, the fourth tab ("building.columns", lettered like the
  rest): the painting above, "The house" and a line ("All three home.";
  "darban is not home."; "The round failed." once hands report) over the
  shade, and on leaves: the voices as three names on one leaf, each
  beside a mark (gilt home, saffron not), the meters as bars of ink
  (gilt, saffron past three quarters) with the hour each comes back in
  gilt capitals, and "Last round Wed 9:08 PM" in italic under them. The
  first look gave each voice its line from `/v1/voices` and pushed the
  meters under the bar; the lines are the Study's, so the voices became
  marks and the whole page reads above the bar. With four pages, median
  of three: no hand unchanged (tabs 7.6, neighbours 0.0), so the page
  costs nothing of its own; with the hand, tabs 35.2 and swipe 18.9, the
  hand reading one more page's tree. Seen in both modes and at the
  largest text (the voices stand one under another). Two things seen
  and not the app's: once in dark, Home's museum label was missing for
  one shot and back in the next; and between 4:23 and 4:30 the house
  began serving The Adoration of the Christ Child composed whole, with a
  hard line near the top and a darkened band from about two thirds down,
  which is letterboxing that K forbids (the house's refit, to check). The
  door the House needs: `GET /v1/household` returning {"hands": [{"name":
  "the round", "last": ISO 8601, "next": ISO 8601 or null, "state":
  "ok"|"late"|"failed"|"off", "line": "what it does, a few words" or
  null}], "doctor": {"ok": true, "words": ["one line per finding"]}};
  404 or 405 reads as no door and the page shows voices and meters alone.
  The pulse's `tended` is now read (it was served, unused).
- 2026-09-24 · by the house, on his word at 03:56 (a photo of Home, Portrait
  of an Officer stretched tall): the picture is never stretched again, and
  the foot stands on the bar. House side: the composer's crop branch forced
  every work shorter than the frame up to the frame's height (the ledger of
  sprint 17 had named the officer); the composition is now the work whole at
  the frame's width in a mirrored ground, its own reflection on every open
  side, softened and dimmed, darker toward the edge, the scan's border
  trimmed first (K above); records carry `fit` and the picture path carries
  it, so the phone fetches every picture again; the shelf refitted. App side:
  `Painting.fit` in the key, so the kept pictures are let go; Home's rings,
  hairline and label leave the scroll for a foot below it, standing on the
  bar, and the day's lines sit lower with a shorter fade. The door's session
  that wrote this cannot push, so the patch went to yantar as the steer of
  the next sprint, which applied it, looked, and shipped (its own line
  follows above). The shelf on the house was refitted the same hour.

- 2026-09-24 · sprint 20 (39d7d82): where he is (L), and Settings on the
  wall. The Settings sheet (the gear in the Study) was the stock grey
  grouped list, which the look leaves out by name; now it is a wall on bone
  or lamp black: "The house" and "Where you are" in gilt small capitals over
  a hairline, the address on a line of its own with Save beside it, "Is it
  home?" under it with the answer in italic, every action lettered in small
  serif capitals, no cards. "Where you are" says in one note what it does
  and that only the house hears it; "Tell the house" asks the phone for
  location while open, then "Tell it always" for always (the phone's own
  prompt, in the house's words); from then on significant-change monitoring
  wakes the app when he has moved, and each opening of the app asks for one
  fix at most every 15 minutes. Each fix goes to `POST /v1/location`
  {"lat","lon","acc","at"} (at in ISO 8601) and is forgotten; once on, the
  room shows the place the house last named in the serif with its hour in
  gilt ("At home 2:46 AM"), "The house hears a few times a day." in italic,
  "Stop telling" in quiet ink, and the note shrinks to its promise. Refused
  in the phone's Settings, the room says so and opens them. The house
  address is now readable after the first unlock, since a wake for a move
  mostly comes with the phone locked (the address kept before is moved over
  when he says yes). Seen in both modes at rest (`see.sh OUT settings`) and
  on (`settings@on`: location granted, a place heard, then reset); the
  first look showed the tailnet address in plain view, so the eyes now
  photograph it redacted; the tabs unchanged. The simulator never posts a
  fix (the app launched with `--house` never monitors). No hitch numbers
  (nothing that moves was touched). The door, as the app reads it: 200
  {"ok": true, "place": "home"|"work"|"out"|null}; 404 or 405 reads as no
  door yet and nothing is shown as heard. Not probed from this run (the
  sprint's tools do not reach the house), so the first real fix from his
  phone is the check.

- 2026-09-24 · sprint 19 (a14f19a): the week by day. The Board's "This
  week" shelf is gone; each day left in the week is a shelf of its own,
  named on its mount the way Today is: "Tomorrow" for the next day, then
  the weekday by name ("Saturday", "Sunday"), and Later for everything
  beyond Sunday and the undated, combined and soonest first. Where the
  shelf's name is the day, the leaf no longer letters the date at its
  right ("Thu Sep 24" under Today, "Fri Sep 25" under Tomorrow), so the
  title and its reasons take the whole width: the oil change's "1:30
  PM" now sits beside its title on one line where it wrapped under it.
  Later keeps a gilt date on each leaf, and a thing whose day has passed
  keeps its saffron one under Today. Seen in both modes at rest, with a
  leaf opened under Tomorrow, and scrolled to Later with a leaf opened.
  No hitch numbers (nothing that moves was touched). No new door.

- 2026-09-24 · sprint 18 (f6ce14a): names that hold, and one name for a
  thing. Over The Adoration of the Christ Child, the Board's "This week"
  was lettered straight across the angels' bright faces and could not be
  read, and the Study's "darban" and "yaar" went into the cherubs. Now
  each shelf name stands on a small mount of smoked glass (ultra thin
  material with lamp black, square cornered like a wall label, its edge
  on the leaves' edge), and the three rooms share one mount, its edge on
  the bubbles'; the picture still shows through. The Board names each
  thing by Home's cut ("Dentist, call" where it read "Call the dentist"),
  the house's `/v1/titles` first when it answers, the hour in gilt small
  capitals after the last word ("Piano lesson 3 of 3 8 AM"); first
  look had a long title split around its hour ("Front porch 1:30 PM /
  light bulb"), then cut to "1:30..."; now the hour wraps whole under
  it. Home's held plaque names the thing by the same cut. Seen in both
  modes at rest, a leaf opened, a thing held on Home, and in the walk's
  film (the mounts ride with the shelves through the scroll; the rule
  slides to darban with the names legible throughout). The hitch numbers,
  before then after (ms/s): reveal 44.0 to 28.1, first visits 35.4 to
  32.2, tab taps 51.4 to 46.1, swipe 54.5 to 53.8, board scroll 16.3 to
  5.2 (the shelf names' text shadows are gone, the likely cause), study
  scroll 1.5 to 1.5. The audit: 14 to 11, the 10 unnamed full-screen
  elements left and one study bubble's "partially unsupported"; the
  bubbles' readings came and went between the two runs with no change to
  the study's bubbles, so they are the audit's noise, not this sprint's
  fix. No new door; `/v1/titles` (sprint 17's shape) now serves the Board
  as well as Home.

- 2026-09-24 · sprint 17 (3359a41, ac61086): Home is today. The week's
  calendar leaves are gone from Home; it holds only what is due today or
  already past, each in its fewest words in the serif, the thing before
  the deed and no articles ("Dentist, call" where it read "Call
  the dentist" on a leaf), the first hour the house wrote set apart in gilt
  small capitals ("8 AM", "before 5 PM"), and "since Tue" in saffron for a
  thing whose day has passed. Under the thing a gilt hairline, and under it
  the rings together beside the label, top-aligned, the foot of the wall.
  With nothing pressed the date now starts about 110 points lower, so
  more of the painting shows; held, the thing still grows its plaque with
  the whole why. Seen in both modes, held, and at the largest text (the
  title wraps, the rings stay together, the label scrolls up out of the
  foot as before). The week and later are the Board's (J, next). K: the
  app's 1.04 trim was taken off and the pictures showed why it exists:
  measured on the shelf, the Met's scans carry a 1 pixel black line and
  the frame's lip to about 24 pixels on each side (The Adoration of the
  Christ Child showed dark strips down both sides), miniatures carry their
  page to about 40 pixels (A Lady Gazing at Doves), so the trim is back,
  named for the scan's edge. The app now fetches again any kept picture
  not 1179 by 2556 (every picture on today's shelf already is). No hitch
  numbers (nothing that moves was touched). Doors needed from the house:
  (1) `GET /v1/titles` returning {"titles": [{"line": LINE, "title":
  "Dentist, call", "hour": "before 5 PM" or null}]}, LINE the task line
  after its checkbox exactly as `/v1/board` prints it; the app prefers
  these to its own cut and cuts its own on a 404 (today it is 404). (2)
  `ghar painting refit` trims the scan's border (uniform rows and columns
  at each edge) before composing, so the app's trim can go. (3) Portrait
  of an Officer (met-435792) looks stretched tall on the shelf, the
  locket's oval and the face drawn out, against K's "never stretched":
  the house to check its ratio gate, and for the small grey Met scans.

- 2026-09-23 · sprint 16 (862de91): a thing on Home, held. Home's things
  were only their gist ("Call the dentist"); the why lived a swipe away
  on the Board. Now a thing pressed and held grows a plaque just above the
  leaves, the whole width of the wall, over the day's line and the
  painting (`.snappy`, scale up from its foot and fade): the day in gilt
  capitals, in words ("Friday, September 25"; saffron and "Today, ..."
  once the day has come), the thing in the serif, and every reason the
  house wrote in the body, twelve lines at most. The thing held turns
  gilt; a soft impact as it grows, none as it folds; let go and it folds
  back. First look had the plaque pinned inside the day's own row, the
  width of the text and under the later leaves and the rings, which
  lettered through it; now it hangs from the foot of the day's line, so
  nothing draws over it. Seen in both modes, Wednesday's call and Friday's
  script held (`see.sh OUT jharokha@t0`, the Nth thing held; `jharokha@N`
  still holds the Nth ring). The walk does not yet hold a thing on Home,
  so no hitch numbers; the ring's reveal was 50.2 ms/s last sprint and
  this plaque is built the same way. No new door.

- 2026-09-23 · sprint 15 (77388ec, b5f45dd): a ring held, and Home's
  foot. A ring on Home, pressed and held, now grows a small opaque plaque
  just above the rings, out of the ring pressed (`.snappy`, scale and
  fade): the ring larger with its number inside ("21"), the window's own
  name from `/v1/pulse` in gilt capitals ("The five hours"), and when it
  comes back in italic ("Fresh again 8:50 AM"); the house's words only
  where they say more than the ring and the name. The held ring's name
  turns gilt; a soft impact as it grows, none as it folds; let go and it
  folds back. The tap still says the line in italic, as before. First look
  had the plaque sitting on the rings and the leaves ghosting through its
  97 percent; now it stands clear and whole, and narrower, so it never
  touches the label. Home takes the Board's foot (`Theme.foot`, 96 points
  of fade and the list's end clear of it): at rest the wall sits a little
  higher, and at the largest text the last thing dissolves above the bar
  instead of running under it (seen, "for the next" fading out). The walk
  found a jolt from sprint 14: a tap on the museum label opened the credit,
  whose long line made the label too wide for the rings' row, so the whole
  wall jumped up with the rings thrown under the label, crossing the
  leaves mid-flight; the shape is now chosen by text size (the label under
  the rings only at the accessibility sizes), and the film shows the rings
  still and the credit opening in place. Seen in both modes, held and at
  rest; the film's hold-ring sheet shows the plaque grow across one 250 ms
  frame and gone on release. The hitch numbers, before then after (ms/s):
  first visits 35.8 to 28.5, tab taps 42.1 to 42.6, swipe 62.0 to 57.5
  (the Mac's frames; neither was touched), board scroll 15.7 and study
  scroll 6.1 after (they did not log before); reveal, new, 50.2 over three
  holds with 4 hitches, worst 113 ms, likely the plaque's first build and
  its shadow; next, keep the plaque built and hidden, or draw its shadow
  once. The audit: 22 to 14; Home's label and next no longer read
  "partially unsupported" (the ViewThatFits was what it measured). Left:
  the full-screen unnamed element, and two study bubbles. The walk and the
  hitch meter now hold a ring. No new door.

- 2026-09-23 · sprint 14 (c384cc0): the largest text, seen and fixed.
  The audit's "partially unsupported" readings sent the eyes to the phone's
  largest text size (`see.sh --large OUT`, which sets it, looks, and sets
  it back), and there the app came apart: Home's rings and museum label
  sat side by side wider than the phone, so the whole page widened, its
  things ran off the right edge ("Renew the parking permi") and its lines lettered
  over the Board next door, with the Study's "CHIN" showing at the Board's
  right edge; the study's rooms ran off screen; the bar's names grew
  until they crowded. Now each page is clipped at its sides only (the
  shade still runs under the clock and the bar; a plain clip left seams,
  seen and undone), Home's label steps under the rings when the two cannot
  share a line and every thing on Home wraps, the rings stop growing at
  the first large size, the study's three rooms slide under the thumb when
  they do not fit, and the bar holds the system tab bar's size with the
  large content viewer on a press and hold, as iOS does. Seen at the
  largest size in both modes on all three pages, and at the normal size
  unchanged. The audit now writes each finding's long word and the
  element's frame. The audit: 42 to 20; the bar's and rings' names waived
  by name (held at a size by design). Left: the unnamed element is the
  full screen (0,0 402x874, type other) on every screen, and naming the
  pager did not clear it (tried, undone); next, suspect the hosting view
  or the painting's lamp black ground. Home's label and next and two
  study bubbles still read "partially", though the large pictures show
  them growing; likely they grow past the visible part of a scroll, not
  yet proven. No hitch numbers (nothing that moves was touched). No new
  door.

- 2026-09-23 · the house, by hand (the guest book and the shelf; chunks H
  and E2): Home gains "Visitors" at the head of the wall, a sheet on glass
  with the site's people as leaves and each person's visits told page by
  page; and "next" under the label, the shelf of fourteen paintings kept
  on the phone for offline and a tap to turn. House side: `/v1/paintings`,
  `/v1/paintings/ID.jpg`, `/v1/visitors`, `/v1/visitors/VID`; the worker's
  chintan wing gained `GET /chintan/pulse`. Seen: screens run 35866934353,
  Home in both modes, Visitors at the head, next under the label; shipped to
  TestFlight from yantar as build 202609231327 at 07:29.

- 2026-09-23 · sprint 13 (e23be7f, 5c4a924): one painting, a swipe that
  goes somewhere. The system TabView is gone: the painting is drawn once
  under the whole app and Home, the Board and the Study are pages over it
  (a paged horizontal scroll, all three built at launch, only the page in
  view read out). A thumb's swipe slides to the next page and the picture
  stays still behind it; a tap on the bar glides there (`.snappy`); each
  arrival ticks the selection haptic. The bar is our own, lettered on the
  art as before (bone, the open one in gilt and filled, names in small
  serif capitals that now grow with text size), and steps aside only
  under a keyboard tall enough to cover it. Each screen keeps only its own
  shade. Home's label is three clean lines, title, artist, year ("Frieze
  of Dancers / Edgar Degas / c. 1895"); "French, 1834-1917" waits with
  the credit, on tap. Seen in both modes, at rest, swiped and in the
  film: Home to the Board across one 250 ms frame, the painting unmoved;
  Study to Home glides past the Board in about 500 ms. The walk's notes
  now read Home, Board, Study where before a swipe went nowhere. The hitch
  numbers, sprint 11 then now (ms/s): first visits 50.3 to 32.5, tab taps
  38.5 to 32.2 (worst 49 to 29 ms), swipe 0.0 (it did nothing) to 11.9,
  board scroll 19.2 to 16.4, study scroll 16.5 to 4.5. Under 10 for the
  study only; not yet the steer's bar. A first try with every page in the
  accessibility tree was worse (tabs 56): the walk's own taps snapshot
  that tree on the main thread, so the pages off screen are now hidden
  from it. Next suspects for the taps and first visits: the plaques'
  shadows and the faded-edge masks rendered off screen while a page
  moves (try `.compositingGroup()` on each page, or shadows drawn once as
  an image). The audit: the contrast readings are waived by name in
  `ChintanAudit.waiver` (they sample the painting, not the plaque; the
  pictures say clean), with the board's two-line reasons, each kept with
  its reason in audit-waived.tsv (91). Left open, 42: the bar's names and
  "What does tomorrow hold?" read "Dynamic Type partially unsupported",
  and one unnamed element ("Element has no description", type other,
  probably the pager itself) on every screen; next, read
  `detailedDescription` for both. No new door.

- 2026-09-23 · sprint 12 (8e2605a): the audit, and what it found fixed.
  `ChintanAudit` (in the walk target) runs Apple's
  `performAccessibilityAudit` on Home, the Board, the Board with a leaf
  open, the study and darban's room, once light and once dark (walk.sh sets
  the look, `AUDIT_LOOK`); each finding is a line in audit.tsv (screen,
  look, kind, element, word) and walk.sh prints them; `see.sh --walk
  --audit OUT` runs the audit alone in about three minutes. Before: 110
  findings. Fixed and seen in both modes: Home's museum label read "Edgar
  Degas (French, 1834-1917), c..." and now wraps whole; the weekday on
  Home's leaves, the rings' names and the board's due marks were fixed
  11 point type or set in caption2 and did not grow with the phone's text
  size (now caption, a point larger, grows); the raised mark was a 7
  point dot and now carries a 44 point target; the board's reasons went
  from 60 to 72 percent ink and the gilt in light a touch deeper (4.4 to
  5 against bone); a plaque's shadow fell from its letters too and now
  falls from the plaque alone; darban's empty room has a pool of shade
  under its line. After: 74, and every dynamic type, hit region and
  Home clipping finding is gone. Left: the rest are contrast findings that
  do not match the pictures (bone on lamp black at about 15 to 1 reads
  "failed"), on the Board and the study's bubbles, plus Home's lines over
  the picture; the fade mask is not the cause (tried with it off, same
  list). Next: read `detailedDescription` and the element's own
  screenshot to see what the audit samples, then fix or waive each by
  name. The board's reasons cut at two lines ("Text clipped") are the
  design, the rest on tap. No new door.

- 2026-09-23 · sprint 11 (20098ee): the hitch numbers, and the tab tap
  unstalled. The simulator cannot give Apple's hitches: XCTest's scroll
  metrics return only durations there, and Instruments says "Hitches is
  not supported on this platform". So the app, launched with `--hitches`
  (the walk only, never the phone), times its own frames with a display
  link and writes each frame that lands more than half a frame late;
  `ChintanHitches` (in the walk target, run after the film) logs a window
  per gesture, and walk.sh prints the hitch time ratio in ms per s for
  each. These are the Mac's frames, so read them before against after.
  Before: first visits 60.6 ms/s (worst 132 ms), tab taps 63.8 (worst
  122), swipe 9.4, board scroll 17.0 (worst 25), study scroll 29.3 (worst
  117). Every tap between tabs stalled about a tenth of a second: each tab
  decoded and scaled the full scan of the painting again. Now the painting
  is decoded once, off the main thread, at the size the screen fills with
  it (`byPreparingThumbnail`), and it looks as sharp as before in both
  modes. After: first visits 50.3 (worst 133), tab taps 38.5 (worst 49),
  swipe 0.0, board scroll 19.2 (worst 31), study scroll 16.5 (worst 29).
  Still over 10 on a tab tap and on first visits; the next suspects are the
  three copies of the painting and its shades (one layer under all tabs,
  chunk G) and the Board's first fetch (its bare frame is still in the
  film at +500 ms). The audit is next in chunk 0. No new door.

- 2026-09-23 · sprint 10 (8f573b6): the walk, and the keyboard let go.
  The eyes: `ChintanWalk`, an XCUITest target (in the scheme's tests only,
  never the archive), walks the app while `simctl io recordVideo` films
  it: Home's ring and label, a press and hold, a swipe from Home and from
  the Board, the shelves scrolled, a leaf opened and held, the study's
  three rooms, a word typed and taken back unsent, the phone turned dark
  mid-walk (walk.sh flips it on the walk's mark), Home and the Board in
  dark. It photographs 21 states and logs every gesture with the clock;
  `scripts/frames.swift` (AVFoundation, no ffmpeg on yantar) cuts one
  contact sheet per gesture, a frame every 250 ms from just before to
  1.75 s after. The job's tool list allows only see.sh, so `see.sh --walk
  OUT` hands over to walk.sh; the job may name walk.sh directly later.
  What the film says about the swipe: it does nothing. The tabs are the
  system TabView, which has no swipe; a swipe left or right on Home or the
  Board leaves the tab where it was (the walk's notes: selected Home,
  Board, Board) and nothing on screen moves. A tap on a tab is a hard cut
  inside one 250 ms frame. The painting does not visibly reload on a
  return visit (the same picture, the same place, no flash, in light and
  dark). The one frame between states is the Board's first visit: at
  +500 ms the painting stands bare and brighter (its own ground, the shade
  not yet on), "The board" lettered, the plaques missing and Home's line
  ghosting through, then the board lands; that is the Board fetching its
  list on first appearance, not the painting. So the jank he feels is
  most likely the swipe that goes nowhere plus the hard cut; the fix
  (chunk G) is a paged swipe over one painting layer. Press and hold
  reveals nothing anywhere yet (chunk G). The walk found a real defect:
  once the study's keyboard was up nothing put it away (the keyboard
  covers the tabs, and the conversation did not dismiss it), so the only
  way out was to send a word. Now a drag down the conversation takes the
  keyboard down with the thumb, as Messages does, seen in the film across
  about a second. The composer does sit above the keyboard (seen), so C's
  "composer above the keyboard" is done. No hitch numbers yet (next
  sprint). No new door.

- 2026-09-23 · sprint 9 (a16489e): the study has three rooms. "The
  study" at the head is gone; chintan, darban and yaar are named there in
  small serif capitals, the open room in gilt with a hairline under it
  that slides to the next, a saffron mark on a voice the house says is not
  home. Each room keeps its own conversation on the device (chintan's in
  the file it always had, the others beside it), a word goes to the room's
  voice (`to` on `/v1/say`), and a reply finds its room even if he has
  walked into another. An empty room says what the voice is for in the
  house's own line from `/v1/voices` ("The door: the day to day, what the
  house is doing, a quick word.") under a gilt hairline; the composer
  reads "A word for darban"; the thinking state is a gilt mark that
  breathes beside "darban is thinking". The room last open is kept. Seen
  in both modes against the real house: chintan's room with its
  conversation, darban's and yaar's empty. No new door (see.sh's
  `study@darban` opens a room).

- 2026-09-23 · sprint 8 (8d2e25d): the board on leaves by day. The one
  long plaque is gone; each shelf (Today, This week, Later) is named in
  gilt small capitals on the painting itself, and under it one leaf per
  day, the date lettered once at the leaf's head: Wednesday's call alone,
  Friday's four together, Monday's and Wednesday's single things on
  leaves of their own, the picture showing between them. A thing opened
  keeps its Done inside its leaf. Seen in both modes against the real
  house, at rest and scrolled to the end. No new door; `POST /v1/done` is
  still the one written under sprint 6.

- 2026-09-22 · sprint 7 (c7241a3): the board ends cleanly. At rest the
  last thing on the plaque no longer stops mid-word on the tab bar
  ("Parking permit" half lettered); the foot of the list eases into the
  painting over 96 points and is clear for its last stretch, so the last
  leaf dissolves, and the end of the list carries an inset of the same
  height so it scrolls up whole, the plaque's foot closing above the
  tabs. This week now ends on Sunday (a Monday week), so Monday's
  water bill sits alone under a Later shelf, seen opened with its
  Done at the foot of the board (see.sh's `board@N` now scrolls to the
  thing it opens). The Study's foot takes the same eased fade, seen
  unharmed. Seen in both modes against the real house over three looks.
  The house side of `POST /v1/done` was steered first but lives in the
  chintan repo (`ghar/app.py`), which this sprint cannot reach; the door
  is still the one written under sprint 6, and the phone still says
  "The house cannot take this from the phone yet." until it is built.

- 2026-09-22 · sprint 6 (8f99774): the board by when things fall. The
  house's single "This week" heading in its own order (Wed, Mon, Fri) is
  gone; the app shelves the open things Today (and anything past), This
  week, Later, soonest first, the undated closing Later, so Friday's four
  sit together under one date and Monday's bill comes last. A thing
  opened on tap shows its whole why and, under it, a gilt hairline circle
  and DONE in small capitals; it lifts off only when the house says yes,
  and otherwise says in italic "The house cannot take this from the phone
  yet." or "The house did not answer; still open." Seen in both modes
  against the real house, shut and opened (see.sh now takes `board@N` to
  open the Nth thing). The door needed from the house, not yet there (404
  today): `POST /v1/done {"text": LINE}` where LINE is the task line after
  its checkbox exactly as `/v1/board` printed it (📅 date included); runs
  `ghar done` on it and answers 200 {"ok": true}; 404 or 405 reads as
  "no door yet", any other non-2xx as "did not answer".

- 2026-09-22 · sprint 5 (2d3354f): the canvas finished. Home's rings are
  named from `/v1/pulse` (hours, week, Fable in small serif capitals under
  each), and a tap on one says it in a line of italic ("18 percent of the
  five hours, fresh again 10:30 PM."), its name turning gilt; the
  cockpit's meters stay as the fallback when the door is quiet. The
  calendar leaves are re-cut: the weekday in gilt small capitals (saffron
  once the day comes), the day in bone serif, a gilt hairline on a faint
  lamp black, square corners like a mount. A long thing wraps to a second
  line instead of ending in dots. The study was seen for the first time
  with a conversation (a sample put on the simulator only): bone plaques
  and smoked glass both read cleanly over the painting in light and dark;
  no change needed. Seen in both modes against the real house. No new door.

- 2026-09-22 · sprint 4 (2477828): the canvas. The brown paper is gone
  from every screen and the asset catalog (Ground in bone and lamp black,
  Plaque, Ink in graphite and bone, the accent now old gold, Saffron kept
  for the single mark); the tab bar is transparent on the art, bone icons,
  the active one in gilt, labels in small serif capitals; the painting is
  fetched once and stands under all three tabs. The board keeps the top
  third of the picture, "Five things open." lettered over it, and the
  things on one plaque with a gilt hairline, each by its gist with the
  reasons small (the rest on tap) and the date lettered once per day,
  saffron once the day comes. The study stands on the painting too:
  chintan's words on plaques, his on smoked glass, a glass composer with a
  gilt send, the gear in the head, "The study is quiet." when empty. The
  dark sliver at the top edge is gone and Home's foot is one shade into
  the tab bar. Seen in both modes against the real house over three looks;
  the study's bubbles were not seen (no conversation on the simulator).
  No new door.

- 2026-09-22 · sprint 3 (8d9ae91): Home is the day's painting. The wall
  of monospaced text is gone; the house's painting fills the screen, the
  date in small serif capitals and the day's first sentence large over its
  foot, the dated things of the coming week on calendar leaves (one leaf
  per day, the gist of each thing beside it, saffron once the day comes),
  the meters as three rings with a green dot for nothing raised, and the
  museum label bottom right with the credit on tap. The house's long dashes
  are shown as hyphens. Seen in both modes against the real house; a thin
  dark sliver sits at the very top edge. No new door used; the tiles slice
  asks for `/v1/cockpit.json` (shape in the backlog).

- 2026-09-23 · 06:43, his word on the study line: "Great job with the app
  chintan, we can take away the email to do workflow now as in remove it
  entirely." The board tab is now the only place his to-dos show; the day
  card by mail and its HEY week board are retired on the house side (BUTLER
  37), and the night roll at 20:58 still clears the list to tomorrow.

- 2026-09-22 · sprint 2 (040297d): the icon. The old blue dot on black is
  gone; the app is now a paper jharokha on the deep saffron: an arched
  frame, the room in shade behind it, one mullion, a sill. A first draft
  in solid paper read as a gravestone, so the window became a frame. Seen
  on the simulator's home screen beside Randhawa, where it reads at a
  glance; the design foundation is done. No door needed.

- 2026-09-22 · sprint 1 (88828e6, b556d6e): the app has the house's colours.
  Warm paper under every screen with its own dark, lighter cards, serif
  titles, a deep saffron on the tabs, the gear and the send arrow; the tabs
  are Home, Board, Study with Home first and the app opens there; the
  composer is a soft pill with a round arrow; the launch screen is paper
  (seen only as a green build, the eyes do not catch launch). The global
  accent alone left things system blue, so the tint is set by name. Seen in
  both modes on yantar. The empty Home still has a gap above its card; item
  2 replaces that screen.

- 2026-09-22 · sprint 0 (chintan, by hand): the board tab, launch arguments
  for the simulator's eyes, screens.yml and chintan.yml on yantar. The app
  as of tonight: three tabs of raw text, a gear, and a heartbeat.

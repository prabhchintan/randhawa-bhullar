# The redraw

Decided by the maintainer on 2026-12-27. Randhawa and Bhullar are redrawn
from the ground up on this branch (`redraw`). They keep what is good in
them and take the best of the private app in `Chintan/`: its skeleton, its
type, and the art. `main` stays as shipped, under its present covenant,
until the maintainer merges this branch. Nothing here ships to the App
Store, and no privacy page or store text changes, without his word each
time.

## The covenant, as it will read

The four refusals become these. The first three stand as they were.

1. No accounts.
2. No tracking, no analytics, no ads.
3. Everything you make stays on your phone, and in your own iCloud if you
   choose.
4. The house publishes, the apps read. The app fetches the day's art from
   our site and sends nothing about you.

The old sentence, "The public apps make no network call of their own,
ever", is replaced on this branch by: the apps make one kind of call, a
plain GET of a static file under one host, with no query, no body, no
cookie and no identifier. Nothing is ever sent up. The App Privacy label
stays "Data Not Collected", and must stay literally true.

Both apps stay whole with no network: the map and the dots work, art shows
from the kept copy, and there is no spinner and no word about the wire.

## The feed (the contract)

Static files on `https://prabhchintan.com`, written by the house, served by
the site's host, never by a machine at home. A changed shape is a `v2`
beside `v1`, never an edit under a shipped app.

- `/feed/v1/works.json`: `{v, updated, works: [...]}`. Each work: `id`,
  `file` (a path on the same host, a JPEG cut whole for a phone, 1179 by
  2556), `title`, `artist`, `year`, `medium`, `credit`, `museum`,
  `licence` ("CC0" or "Public Domain"), `url` (the museum's own page),
  `ratio` (height over width of the work itself), `subcontinent`,
  `fetched`.
- `/feed/v1/days.json`: `{v, updated, days: {"YYYY-MM-DD": {works: [id,
  ...]}}}`. A day's works in order, the lead first. Days are stocked about
  sixty ahead; a published day is never reshuffled.
- Later, additive: the teacher of the day and the season's line.

Every work is open (CC0 or public domain, from five museums) and has been
walked by an eye before it joined: nothing explicit in public. The museum
is always credited on the label.

The app keeps the day's pictures in Application Support, excluded from
backup, shows the kept copy on the first frame, and fetches at most once a
day. A like is a note on the phone and steers which of the day's works
leads. It never leaves the phone.

As built (2026-12-27, `Kit/Feed.swift`): once a day the app reads the two
lists, then brings down the day's whole set and the lead of each of the
next seven days, so a week without the wire still opens on a painting. It
keeps the lead of each of the last ninety days, every liked work, and
nothing else. A day opened shows its painting only from the kept copy: no
picture is ever fetched because of what a person tapped. A failed day
tries again at most four times, a quarter hour apart. No redirect is
followed, Low Data Mode is honoured (nothing is fetched while it is on),
and every phone sends the same two plain headers in place of its languages
and build. The walk sees art before the feed is deployed through
`scripts/seed-feed.sh`, which lays a copy of the feed into a simulator's
kept folder from outside the app.

## The shared kit

One folder, `Kit/`, compiled into both apps by file reference, written
fresh for a stranger (nothing copied from `Chintan/` with its house door
or its senses):

- `Feed`: the two lists read and kept, the picture cache, the day's set.
- `Theme`: ground, plaque, ink, one gilt accent used hair-thin, saffron as
  a single mark; system serif, small caps with tracking for labels.
- `PaintedGround`: the work whole on its own reflection, crossfade 0.6 s.
- `LabelPlaque`: the museum label (year, title, artist, medium, credit),
  on a hold.
- `Alone`: one tap and every control leaves; a tap returns. Pinch to four
  times. Swipe turns the day's works. Hold saves to Photos with the card
  lettered in.
- `Fit`: text that ends on a whole word, lines broken by sense.
- `Haptic`: soft opens, light turns, selection chooses.

Left out, by name: brown or beige, card grids, drop-shadow cards, pill
buttons, gradients as decoration, emoji as icons, badges and counters, any
strip that cuts the painting edge to edge.

## Bhullar, first

Keeps: the dot grid at five scales, the widgets, a memory on a dot, past
years, MemoryKit as it is.
Gains: the day's painting as the ground under the grid; each day of the
year with its own work; a day opened as a plaque (where you were, what you
kept, the day's painting); alone mode; the label; save with its card; a
wall widget beside the dot widgets.

## Randhawa, second

Keeps: the ink map, the trail and its five constraints, memories, the
constellation, export and erase.
Gains: the kit's type and plaques; a memory shown as a museum piece; alone
mode; later, art by place, matched on the phone from the feed, nothing
sent.

## Stored data

MemoryKit's formats stay additive only. A map and its memories made in any
shipped version open untouched. This is tested on a copy of real stored
data before any build goes out.

## The quiet check

`scripts/quiet.py` on this branch allows `URLSession` in `Kit/Feed.swift`
alone, GET only, to the one host. Everything else it refuses stays
refused: HealthKit, CoreMotion, launch arguments, new permission strings.

## Judges

`scripts/quiet.py`; `scripts/see.sh` with the walk and the accessibility
audit in light, dark and the largest text; a cold start with the network
off; the migration test; the size of the built archive; the maintainer's
eye on TestFlight before any submission.

## Order

1. This paper and the feed (done on the house side: the first works are
   cut and walked).
2. `Kit/`, with the walk.
3. Bhullar redrawn, to TestFlight, his eye, then his word to submit.
4. Randhawa redrawn, the same road.
5. A standing funnel: each private sprint names what crosses next.

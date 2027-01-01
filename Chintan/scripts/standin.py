"""A stand-in for the house, for the eyes alone (see.sh).

The plates of the app are taken against this, never the real house, so a
plate reads the same whenever it is taken and nothing of anyone's life is
ever in one. Every body is a frozen one from scripts/fixtures: invented
people, an invented letter, and three open-access paintings (one of middle
tone, one pale, one dark). Every request is written to LOG, one line each,
so a look can count what the app asked.

What it serves, and the small files beside LOG that steer it between
launches without a restart:

    GET /v1/home            home-NAME.json, NAME from LOG.home (typical, long,
                            empty); the lead painting from LOG.lead (an id on
                            the shelf); an ETag, and 304 when it is sent back.
                            404 while LOG.nohome exists, so the app is seen
                            on the house's older doors.
    GET /v1/paintings       the shelf, the lead first; /v1/paintings/ID.FIT.jpg
    GET /v1/kept            his own wall: the shelf's works, the last first
    GET /v1/letter          the letter, its number from LOG.issue (65)
    GET /fx/white.png       a drawing on a white ground, made here
    GET /fx/wide.png        a wide dark picture, made here
    GET /fx/river.jpg       a tall painting at its own shape, as a museum serves it
    GET /v1/visitors        the book; while LOG.nobody exists only the people
                            of the week before, the newest on the day
                            home-empty.json names ("Nobody new since Monday")
    GET /v1/visitors/ID     one person, with invented visits
    GET /v1/board           five invented things (the older doors' Home)
    GET /v1/wall/next       the widget's next work: the shelf's lead, whatever
                            the frame (the phone's cut, not the house's own
                            cut for a widget's shape)
    GET /v1/glance          the widget's peek: an invented line, Imbox and day
    GET /v1/places          the circles to watch, from LOG.places (a JSON list;
                            none while it is missing), and their tag
    GET /v1/health          ok
    POST /v1/location       200 with the places' tag; 503 while LOG.deaf exists
    POST anything else      200, and the body kept in LOG

The days in the book are moved by whole days, so the newest visit is always
within the last day or two and every hour stays the waking hour it was
frozen at. Anything else answers 404, and the app falls back on what it holds.

    python3 -I standin.py PORT LOG
"""
import datetime
import hashlib
import json
import os
import re
import struct
import sys
import time
import zlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

LOG = sys.argv[2]
FIX = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fixtures")
# When the fixtures were frozen; every day in them is moved from here to today.
FROZEN = 1798205400
# The newest visit home-empty.json names: the Monday before.
MONDAY = 1797864480


def moved():
    """Whole days since the fixtures were frozen, in seconds, so an hour of the day stays itself."""
    return max(0, int(time.time()) - FROZEN) // 86400 * 86400


def said(name, default=""):
    try:
        return open(LOG + "." + name).read().strip() or default
    except OSError:
        return default


def fixture(name):
    with open(os.path.join(FIX, name)) as f:
        return json.load(f)


def shelf():
    works = fixture("paintings.json")["paintings"]
    lead = said("lead")
    return sorted(works, key=lambda p: p.get("id") != lead) if lead else works


def home():
    name = said("home", "typical")
    body = fixture(f"home-{name}.json")
    body["painting"] = dict(shelf()[0])
    if name == "long":
        body["painting"]["title"] += ", the page with the parrot who keeps the merchant's wife at home by telling her stories"
    for row in body.get("rows", []):
        if "newest" in row:
            row["newest"] += moved()
    return body


def book():
    people = fixture("visitors.json")["visitors"]
    if os.path.exists(LOG + ".nobody"):
        # Nobody new: the two of this week never came, and the next was last here on Monday.
        people = people[2:]
        people[0]["first"] = MONDAY - 274
        people[0]["last"] = MONDAY
    for p in people:
        p["first"] += moved()
        p["last"] += moved()
    return people


def person(pid):
    for p in book():
        if p["id"] != pid:
            continue
        pages = [("/", "The front page"), ("/work", "Work"), ("/writing/on-maps", "On maps"),
                 ("/about", "About"), ("/writing", "Writing")]
        visits = []
        for n in range(p["visits"]):
            at = p["last"] - n * 6 * 86400 - 1200 * n
            steps = [{"page": page, "title": title, "seconds": 20 + 37 * ((n + k) % 4)}
                     for k, (page, title) in enumerate(pages[: 2 + (n + p["pages"]) % 3])]
            visits.append({"id": f"{pid}-v{n}", "at": at, "seconds": sum(s["seconds"] for s in steps),
                           "pages": len(steps), "source": p["source"], "referrer": None,
                           "device": p["device"], "place": p["place"], "network": p["network"],
                           "scroll": 40 + 20 * (n % 3), "steps": steps,
                           "links": ["https://example.org/a-paper"] if n == 0 else []})
        return dict(p, visitList=visits)
    return None


def board():
    day = datetime.date.today()
    on = lambda n: (day + datetime.timedelta(days=n)).isoformat()
    things = [
        f"- [ ] Return the library books, due back today \U0001F4C5 {on(0)}",
        f"- [ ] Pay the water bill (a late fee after Friday; the account number is on the last letter) \U0001F4C5 {on(-2)}",
        f"- [ ] Water the ferns \U0001F4C5 {on(0)}",
        f"- [ ] Post the birthday card, so it lands by the weekend \U0001F4C5 {on(1)}",
        f"- [ ] Sharpen the kitchen knives \U0001F4C5 {on(9)}",
    ]
    return "OPEN\n" + "\n".join(things) + "\n"


def places():
    listed = json.loads(said("places", "[]"))
    return {"tag": hashlib.sha1(json.dumps(listed).encode()).hexdigest()[:8], "places": listed}


def png(width, height, colour):
    """A picture made here, one pixel at a time: colour(x, y) gives (r, g, b)."""
    rows = b"".join(b"\x00" + bytes(c for x in range(width) for c in colour(x, y)) for y in range(height))

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))


def white(x, y):
    # Two curves and their axes, in graphite on white, as a diagram comes.
    w, h = 480, 300
    ink, gold = (52, 50, 48), (170, 130, 60)
    if (x in (40, 41) and 30 <= y <= 260) or (y in (259, 260) and 40 <= x <= 450):
        return ink
    if 42 <= x <= 450:
        t = (x - 42) / 408
        if abs(y - (250 - 200 * t * t)) < 2:
            return ink
        if abs(y - (250 - 150 * t ** 0.5)) < 2:
            return gold
    return (255, 255, 255)


def wide(x, y):
    # A night sea and a low horizon: a wide dark picture.
    w, h = 640, 270
    if y < 150:
        k = y / 150
        return (int(18 + 60 * k), int(26 + 58 * k), int(52 + 50 * k))
    k = (y - 150) / 120
    wave = 10 if (x + 3 * y) % 37 < 3 else 0
    return (int(14 + 16 * (1 - k)) + wave, int(30 + 24 * (1 - k)) + wave, int(46 + 28 * (1 - k)) + wave)


PICTURES = {}


def picture(name):
    if name not in PICTURES:
        PICTURES[name] = png(480, 300, white) if name == "white" else png(640, 270, wide)
    return PICTURES[name]


class Door(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def note(self, body=b""):
        with open(LOG, "a") as f:
            f.write(f"{time.time():.1f} {self.command} {self.path} {body.decode(errors='replace')}\n")

    def send(self, code, data=b"", kind="application/json", tag=None):
        self.send_response(code)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(data)))
        if tag:
            self.send_header("ETag", tag)
        self.end_headers()
        self.wfile.write(data)

    def answer(self, code, obj):
        self.send(code, json.dumps(obj).encode())

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if self.path == "/v1/location":
            if os.path.exists(LOG + ".deaf"):
                with open(LOG, "a") as f:
                    f.write(f"{time.time():.1f} DEAF {self.path}\n")
                return self.answer(503, {})
            self.note(body)
            return self.answer(200, {"place": "out", "places": places()["tag"]})
        self.note(body)
        self.answer(200, {"ok": True})

    def do_GET(self):
        self.note()
        path = self.path.split("?")[0]
        if path == "/v1/health":
            return self.answer(200, {"ok": True})
        if path == "/v1/places":
            return self.answer(200, places())
        if path == "/v1/home":
            if os.path.exists(LOG + ".nohome"):
                return self.answer(404, {})
            data = json.dumps(home(), sort_keys=True).encode()
            tag = '"' + hashlib.sha1(data).hexdigest()[:16] + '"'
            if self.headers.get("If-None-Match") == tag:
                return self.send(304, tag=tag)
            return self.send(200, data, tag=tag)
        if path == "/v1/paintings":
            return self.answer(200, {"paintings": shelf()})
        if path == "/v1/kept":
            # his own wall: the shelf's works, the last first, so its lead is not the day's
            return self.answer(200, {"paintings": shelf()[::-1]})
        if re.fullmatch(r"/v1/paintings/[A-Za-z0-9.-]+\.jpg", path):
            file = os.path.join(FIX, os.path.basename(path))
            if not os.path.isfile(file):
                return self.answer(404, {})
            with open(file, "rb") as f:
                return self.send(200, f.read(), "image/jpeg")
        if path == "/v1/letter":
            house = "http://" + self.headers.get("Host", "127.0.0.1")
            text = json.dumps(dict(fixture("letter.json"), issue=int(said("issue", "65"))))
            return self.send(200, text.replace("HOUSE/", house + "/").encode())
        if path in ("/fx/white.png", "/fx/wide.png"):
            return self.send(200, picture(path[4:-4]), "image/png")
        if path == "/fx/river.jpg":
            with open(os.path.join(FIX, "river-landscape.jpg"), "rb") as f:
                return self.send(200, f.read(), "image/jpeg")
        if path == "/v1/visitors":
            return self.answer(200, {"visitors": book()})
        if path.startswith("/v1/visitors/"):
            one = person(path.rsplit("/", 1)[1])
            return self.answer(200, {"visitor": one}) if one else self.answer(404, {})
        if path == "/v1/board":
            return self.answer(200, {"text": board()})
        if path == "/v1/wall/next":
            return self.answer(200, dict(shelf()[0], label="basic"))
        if path == "/v1/glance":
            return self.answer(200, {
                "line": {"kicker": "Paul Baran", "text": "A network with no centre survives the loss of any part"},
                "mail": {"count": 2, "known": True, "lines": [{"who": "The library", "subject": "Two books are due on Friday"},
                                                              {"who": "A cousin", "subject": "Photographs from the wedding"}]},
                "day": {"kicker": "Friday, December 25", "lines": [{"k": "today", "t": "Return the library books", "hot": True},
                                                                   {"k": "sat", "t": "Post the birthday card"}]}})
        self.answer(404, {})


ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Door).serve_forever()

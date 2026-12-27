#!/bin/bash
# For the walk's eyes only: lays a copy of the feed into an app's own kept
# folder on a simulator, so the screens can be seen with art on the wall
# before the feed is deployed, or with the network off. The apps know
# nothing of it: no launch argument, no hidden switch. It writes exactly
# what the app itself would have kept after one good fetch.
#
#   bash scripts/seed-feed.sh UDID BUNDLE FEED_DIR [DAYS]
#
# FEED_DIR holds works.json, days.json and the pictures as <id>.jpg, in any
# layout. DAYS is how many days from today to stock (default 8): the first
# day's whole set, then each day's lead. The app must be installed.
set -euo pipefail
UDID=$1
BUNDLE=$2
FEED=$3
DAYS=${4:-8}
DATA=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data)
KEPT="$DATA/Library/Application Support/Feed"
mkdir -p "$KEPT/pictures"
python3 - "$FEED" "$KEPT" "$DAYS" <<'PY'
import datetime, json, os, shutil, sys
feed, kept, count = sys.argv[1], sys.argv[2], int(sys.argv[3])
def find(name):
    for root, _, files in os.walk(feed):
        if name in files:
            return os.path.join(root, name)
days = json.load(open(find("days.json")))["days"]
today = datetime.date.today()
wanted = []
for step in range(count):
    ids = days.get((today + datetime.timedelta(days=step)).isoformat(), {}).get("works", [])
    wanted += ids if step == 0 else ids[:1]
placed = 0
for work in dict.fromkeys(wanted):
    source = find(work + ".jpg")
    if source:
        shutil.copyfile(source, os.path.join(kept, "pictures", work + ".jpg"))
        placed += 1
for name in ("works.json", "days.json"):
    shutil.copyfile(find(name), os.path.join(kept, name))
print(f"seeded {placed} picture(s) of {len(dict.fromkeys(wanted))} wanted into {kept}")
PY

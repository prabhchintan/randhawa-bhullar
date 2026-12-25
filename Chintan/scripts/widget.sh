#!/bin/bash
# The house's eyes on the widget (chunk Q): build for testing, then the test
# ChintanWidgetEyes drives the simulator's home screen into the widget
# gallery, photographs chintan's widget at each size as the gallery shows it,
# adds the large one and photographs it standing, then takes it off again.
# Prints the picture paths and what the widget kept of each frame. The house
# it asks is the stand-in on this Mac (standin.py: a frozen work, an invented
# line, Imbox and day), never the real one, so a plate holds nothing of his
# life; the stand-in hands every frame the phone's cut, so how the house cuts
# a work for a widget's shape is not what these plates show.
#
#   bash Chintan/scripts/widget.sh OUTDIR          WIDGET_LOOK=light for light
#
# --typed (or WIDGET_TYPED=1): the build is lettered a house that refuses (127.0.0.1:9),
# the stand-in's address is saved as if typed in Settings, and the widget's kept
# works are cleared first; a work hung then came through the typed address.
set -euo pipefail
if [ "${1:-}" = "--typed" ]; then WIDGET_TYPED=1; shift; fi
OUT=${1:?usage: widget.sh [--typed] OUTDIR}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
PORT=8799
CHINTAN_HOUSE=127.0.0.1:$PORT
DD=${SEE_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chintan-see}
DEVICE=${SEE_DEVICE:-iPhone 16 Pro}
rm -rf "$OUT"
mkdir -p "$OUT"
UDID=$(xcrun simctl list devices available -j | DEVICE="$DEVICE" python3 -c '
import json, os, sys
devs = [d for ds in json.load(sys.stdin)["devices"].values() for d in ds if d["name"] == os.environ["DEVICE"]]
devs.sort(key=lambda d: d["state"] != "Booted")
if not devs: sys.exit("no simulator called " + os.environ["DEVICE"])
print(devs[0]["udid"])')
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance "${WIDGET_LOOK:-dark}"
LETTERED=${CHINTAN_HOUSE:-}
TYPED=""
DATA="$HOME/Library/Developer/CoreSimulator/Devices/$UDID/data/Containers/Data"
# The widget's kept works, wherever the simulator gave it a container.
walls() { find "$DATA" -type d -path "*/Library/Application Support/wall" 2>/dev/null || true; }
if [ "${WIDGET_TYPED:-}" = 1 ]; then
  LETTERED=127.0.0.1:9
  TYPED=${CHINTAN_HOUSE:-}
fi
# What a past look kept is never in this one's plates.
walls | while IFS= read -r d; do rm -rf "$d"; echo "cleared a kept wall"; done
: > "$OUT/standin.heard"
python3 -I "$HERE/standin.py" "$PORT" "$OUT/standin.heard" &
STANDIN=$!
trap 'kill "$STANDIN" 2>/dev/null || true' EXIT
XCB=(-project "$ROOT/Chintan/Chintan.xcodeproj" -scheme Chintan -configuration Debug
     -destination "id=$UDID" -derivedDataPath "$DD" CHINTAN_HOUSE="$LETTERED")
if ! xcodebuild "${XCB[@]}" -only-testing:ChintanWalk build-for-testing > "$OUT/build.log" 2>&1; then
  grep -E -B2 -A6 "error:" "$OUT/build.log" | tail -80
  echo "BUILD FAILED"
  exit 1
fi
TEST_RUNNER_WALK_OUT="$OUT" TEST_RUNNER_CHINTAN_HOUSE="${CHINTAN_HOUSE:-}" TEST_RUNNER_CHINTAN_TYPED="$TYPED" \
  xcodebuild "${XCB[@]}" -only-testing:ChintanWalk/ChintanWidgetEyes test-without-building > "$OUT/test.log" 2>&1 \
  || echo "the test said no; read $OUT/test.log"
# What the widget kept in its own container: the record the house gave each frame.
# A file newer than this run's build log was written by the widget in this run.
walls | while IFS= read -r d; do
  for f in "$d"/*.json; do
    if [ -f "$f" ]; then
      NEW=old; [ "$f" -nt "$OUT/build.log" ] && NEW="this run"
      echo "KEPT ($NEW) $(basename "$f"): $(head -c 300 "$f")"
    fi
  done
done
echo "what the widget asked the stand-in:"
awk '{print $2, $3}' "$OUT/standin.heard" | sort | uniq -c
echo "pictures:"
ls "$OUT"/*.png 2>/dev/null || echo "none"

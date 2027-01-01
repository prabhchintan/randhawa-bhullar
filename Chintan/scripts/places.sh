#!/bin/bash
# The watched places, proved on the simulator against the stand-in house
# (standin.py), never the real one. First the pure parts (PlacesTests), then
# the app itself, launched with no --house so its senses are awake, its
# address the build's own (the stand-in's). The simulator is put outside an
# invented circle, then inside, then outside again, and what the house heard
# is read from the stand-in's log: in front, in the background, with the
# house deaf for a while, after a fresh launch, with the list emptied, and
# with Always taken back. Leaves results.tsv and the bodies under OUTDIR;
# exits 1 when any check fails.
#
#   bash Chintan/scripts/places.sh [--built] OUTDIR    --built: the last build
#                                                      as it is, no unit tests
set -euo pipefail
READY=""
if [ "${1:-}" = "--built" ]; then READY=1; shift; fi
OUT=${1:?usage: places.sh OUTDIR}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
DD=${SEE_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chintan-see}
DEVICE=${SEE_DEVICE:-iPhone 16 Pro}
APPID=Prabhchintan.Chintan
PORT=8799
rm -rf "$OUT"
mkdir -p "$OUT"
UDID=$(xcrun simctl list devices available -j | DEVICE="$DEVICE" python3 -c '
import json, os, sys
for devs in json.load(sys.stdin)["devices"].values():
    for d in devs:
        if d["name"] == os.environ["DEVICE"]:
            print(d["udid"]); raise SystemExit
sys.exit("no simulator called " + os.environ["DEVICE"])')
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null

XCB=(-project "$ROOT/Chintan/Chintan.xcodeproj" -scheme Chintan -configuration Debug
     -destination "id=$UDID" -derivedDataPath "$DD" "CHINTAN_HOUSE=127.0.0.1:$PORT")
if [ -z "$READY" ] && ! xcodebuild "${XCB[@]}" -only-testing:ChintanWalk build-for-testing > "$OUT/build.log" 2>&1; then
  grep -E -A5 "error:" "$OUT/build.log" | sed "s#$ROOT/##" | head -120
  echo "BUILD FAILED"
  exit 1
fi
# Made-up places are never told to a real house.
BUILT=$(plutil -extract ChintanHouse raw "$DD/Build/Products/Debug-iphonesimulator/Chintan.app/Info.plist")
[ "$BUILT" = "127.0.0.1:$PORT" ] || { echo "the build is not addressed to the stand-in"; exit 1; }
[ -n "$READY" ] || grep -E "warning:" "$OUT/build.log" | grep -F "/Chintan/" | sed "s#$ROOT/##" | sort -u | head -20 || true

HEARD="$OUT/standin.heard"
: > "$HEARD"
python3 -I "$HERE/standin.py" "$PORT" "$HEARD" &
STANDIN=$!
finish() {
  kill "$STANDIN" 2>/dev/null || true
  xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
  xcrun simctl location "$UDID" clear 2>/dev/null || true
  xcrun simctl uninstall "$UDID" "$APPID" 2>/dev/null || true
  xcrun simctl shutdown "$UDID" 2>/dev/null || true
}
trap finish EXIT

STATUS=0
say() {  # say PASS|FAIL NAME
  printf '%s\t%s\n' "$1" "$2" | tee -a "$OUT/results.tsv"
  [ "$1" = PASS ] || STATUS=1
}
if [ -n "$READY" ]; then :
elif xcodebuild "${XCB[@]}" -only-testing:ChintanWalk/PlacesTests test-without-building > "$OUT/test.log" 2>&1; then
  say PASS "the pure parts: $(grep -c "^Test Case.*passed" "$OUT/test.log" || true) tests"
else
  say FAIL "the pure parts"
  grep -E "error:|failed" "$OUT/test.log" | sed "s#$ROOT/##" | head -30
fi

# How many times the house heard KIND of NAME, and a wait for the next one.
told() { grep -F "POST /v1/location" "$HEARD" | grep -F "\"kind\":\"$1\"" | grep -cF "\"name\":\"$2\"" || true; }
await() {  # await KIND NAME COUNT SECONDS
  local n
  for n in $(seq "$4"); do
    [ "$(told "$1" "$2")" -ge "$3" ] && { sleep 1; return 0; }
    sleep 1
  done
}
expect() {  # expect WHAT KIND NAME COUNT
  await "$2" "$3" "$4" "${WAIT:-45}"
  local n; n=$(told "$2" "$3")
  if [ "$n" = "$4" ]; then say PASS "$1"; else say FAIL "$1 (heard $n, wanted $4)"; fi
}
asked() { grep -cF "GET /v1/places" "$HEARD" || true; }
at() { xcrun simctl location "$UDID" set "$1"; }
# A launch, until the house is asked for its list; then a moment for the circles.
start() {
  local n before; before=$(asked)
  xcrun simctl launch --terminate-running-process "$UDID" "$APPID" >/dev/null
  for n in $(seq 15); do
    [ "$(asked)" -gt "$before" ] && { sleep 3; return 0; }
    sleep 1
  done
}
# Long enough for a crossing to have been told, were there one.
QUIET=${QUIET:-15}

MUSEUM='{"id": "the-museum", "lat": 10.5, "lon": 20.25, "r": 150}'
GARDEN='{"id": "the-garden", "lat": 10.6, "lon": 20.25, "r": 200}'
AWAY=10.55,20.25
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl uninstall "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl install "$UDID" "$DD/Build/Products/Debug-iphonesimulator/Chintan.app"
# An address typed in an older look outlives the app in the simulator's
# Keychain and wins over the build's, so the stand-in's is saved over it, and
# no sense is awake until the stand-in itself has heard the app.
xcrun simctl spawn "$UDID" defaults write "$APPID" phone.telling -bool NO
xcrun simctl launch "$UDID" "$APPID" --typed "127.0.0.1:$PORT" >/dev/null
for n in $(seq 20); do grep -qF "GET /v1/home" "$HEARD" && break; sleep 1; done
grep -qF "GET /v1/home" "$HEARD" || { say FAIL "the app talks to the stand-in"; exit 1; }
xcrun simctl terminate "$UDID" "$APPID"
xcrun simctl privacy "$UDID" grant location-always "$APPID"
xcrun simctl spawn "$UDID" defaults write "$APPID" where.telling -bool YES
echo "[$MUSEUM]" > "$HEARD.places"
at "$AWAY"
start
if [ "$(asked)" -ge 1 ]; then say PASS "launch: the list is read"; else
  say FAIL "launch: the list is read"
  xcrun simctl spawn "$UDID" launchctl list | grep -F "$APPID" || echo "the app is not running"
  exit 1
fi
if [ "$(told exit the-museum)" = 0 ]; then say PASS "launch: a first report of outside is not an exit"; else say FAIL "launch: a first report of outside is not an exit"; fi

at 10.5,20.25
expect "in front: coming is told once" enter the-museum 1
at "$AWAY"
expect "in front: going is told once" exit the-museum 1

# Another app in front, so chintan is in the background.
xcrun simctl launch "$UDID" com.apple.Preferences >/dev/null
sleep 5
at 10.5,20.25
expect "in the background: coming is told once" enter the-museum 2

# The house deaf: the going is held, and told with the next word it hears.
: > "$HEARD.deaf"
at "$AWAY"
for n in $(seq 45); do grep -qF "DEAF" "$HEARD" && break; sleep 1; done
sleep 2
grep -qF "DEAF" "$HEARD" || say FAIL "the house deaf: the phone tried"
if [ "$(told exit the-museum)" = 1 ]; then say PASS "the house deaf: nothing heard"; else say FAIL "the house deaf: nothing heard"; fi
rm -f "$HEARD.deaf"
# The list changed meanwhile: the next answer's tag says so.
echo "[$MUSEUM, $GARDEN]" > "$HEARD.places"
at 10.5,20.25
expect "after it: the coming is told" enter the-museum 3
expect "after it: the held going is told too" exit the-museum 2
ORDER=$(grep -F '"name":"the-museum"' "$HEARD" | tail -2 | grep -oE '"kind":"[a-z]+"' | tr -d '\n')
if [ "$ORDER" = '"kind":"exit""kind":"enter"' ]; then say PASS "after it: oldest first"; else say FAIL "after it: oldest first ($ORDER)"; fi

# The new place, known only from the changed tag.
at 10.6,20.25
expect "a changed tag: the new place is watched" enter the-garden 1
expect "a changed tag: the old one still is" exit the-museum 3

# A fresh launch where he already stands says nothing again.
start
sleep "$QUIET"
if [ "$(told enter the-garden)" = 1 ]; then say PASS "a fresh launch: the same coming is not told twice"; else say FAIL "a fresh launch: the same coming is not told twice"; fi
at "$AWAY"
expect "a fresh launch: the going is told" exit the-garden 1

# An empty list: nothing is watched.
echo "[]" > "$HEARD.places"
start
at 10.6,20.25
sleep "$QUIET"
if [ "$(told enter the-garden)" = 1 ]; then say PASS "an empty list: nothing is watched"; else say FAIL "an empty list: nothing is watched"; fi

# Always taken back to While Using: every circle is let go, the list unread.
echo "[$MUSEUM]" > "$HEARD.places"
at "$AWAY"
start
xcrun simctl privacy "$UDID" grant location "$APPID"
BEFORE=$(asked)
xcrun simctl launch --terminate-running-process "$UDID" "$APPID" >/dev/null
sleep 5
at 10.5,20.25
sleep "$QUIET"
if [ "$(told enter the-museum)" = 3 ] && [ "$(asked)" = "$BEFORE" ]; then say PASS "while using: nothing is watched"; else say FAIL "while using: nothing is watched"; fi

grep -F "POST /v1/location" "$HEARD" > "$OUT/bodies.txt" || true
echo "What the house heard:"
cat "$OUT/bodies.txt"
[ "$STATUS" = 0 ] && echo "PLACES OK" || echo "PLACES FAILED"
exit "$STATUS"

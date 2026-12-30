#!/bin/bash
# The house's hands on chintan: the walk (the XCUITest ChintanWalk) takes the
# app through the shell the way a thumb would, on the simulator, against the
# stand-in house (standin.py), never the real one. Home from the kept copy
# with the house away; the letter read, marked, closed and found again where
# it was left; the letter before; the visitors and one person; the line's
# plaque; the label's card, a painting kept, Settings; the painting alone and
# back; the TODAY row; the two notices, LETTER and BOARD, sent by simctl
# push, tapped, and marked done with the app away. Leaves, under OUTDIR: shots/ (a picture at each
# step), results.tsv (each thing checked, PASS or FAIL, and what was seen)
# and audit.tsv (Apple's accessibility audit on Home, the letter, the book
# and Settings, light then dark). Prints the results; exits 1 when the build
# or any check fails.
#
#   bash Chintan/scripts/walk.sh [OUTDIR]           default /tmp/see/walk
#   bash Chintan/scripts/walk.sh --audit [OUTDIR]   the audit alone
set -euo pipefail
ONLY_AUDIT=""
if [ "${1:-}" = "--audit" ]; then ONLY_AUDIT=1; shift; fi
OUT=${1:-/tmp/see/walk}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
DD=${SEE_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chintan-see}
DEVICE=${SEE_DEVICE:-iPhone 16 Pro}
APPID=Prabhchintan.Chintan
PORT=8799
rm -rf "$OUT"
mkdir -p "$OUT/shots"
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
     -destination "id=$UDID" -derivedDataPath "$DD" CHINTAN_HOUSE=)
if ! xcodebuild "${XCB[@]}" -only-testing:ChintanWalk build-for-testing > "$OUT/build.log" 2>&1; then
  grep -E "error:" "$OUT/build.log" | sed "s#$ROOT/##" | sort -u | head -80
  echo "BUILD FAILED"
  exit 1
fi

# A clean copy, so no mark or place of a past walk is in this one.
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl uninstall "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl install "$UDID" "$DD/Build/Products/Debug-iphonesimulator/Chintan.app"
xcrun simctl ui "$UDID" appearance light
xcrun simctl ui "$UDID" content_size large
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 2>/dev/null || true

HEARD="$OUT/standin.heard"
: > "$HEARD"
python3 -I "$HERE/standin.py" "$PORT" "$HEARD" &
STANDIN=$!
finish() {
  kill "$STANDIN" 2>/dev/null || true
  xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
  xcrun simctl status_bar "$UDID" clear 2>/dev/null || true
  xcrun simctl ui "$UDID" appearance light 2>/dev/null || true
  # The simulator is shut when the look is over: left booted, its test
  # daemon held a whole core for three days and the fan with it (2026-12-30).
  xcrun simctl shutdown "$UDID" 2>/dev/null || true
}
trap finish EXIT
sleep 1

# Apple's push as the simulator takes it: the walk leaves a payload beside
# the log, and it is handed to the simulator as if the house had sent it.
(
  while kill -0 "$STANDIN" 2>/dev/null; do
    if [ -f "$HEARD.push" ]; then
      mv "$HEARD.push" "$HEARD.pushed"
      xcrun simctl push "$UDID" "$APPID" "$HEARD.pushed" >> "$OUT/push.log" 2>&1 || true
    fi
    sleep 0.5
  done
) &

# Yesterday's letter read once, then today's, so the phone holds two issues
# and the walk can turn to the one before.
for issue in 64 65; do
  echo "$issue" > "$HEARD.issue"
  xcrun simctl launch --terminate-running-process "$UDID" "$APPID" --house "127.0.0.1:$PORT" --today 2026-12-25 >/dev/null
  sleep 8
done
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true

runner() {  # runner CLASS LOG [LOOK]
  TEST_RUNNER_WALK_OUT="$OUT" TEST_RUNNER_WALK_HEARD="$HEARD" TEST_RUNNER_AUDIT_LOOK="${3:-light}" \
    TEST_RUNNER_CHINTAN_HOUSE="127.0.0.1:$PORT" \
    xcodebuild "${XCB[@]}" -only-testing:"ChintanWalk/$1" test-without-building > "$OUT/$2" 2>&1
}

STATUS=0
if [ -z "$ONLY_AUDIT" ]; then
  runner ChintanWalk test.log || STATUS=$?
  echo "The walk, each thing checked:"
  cat "$OUT/results.tsv" 2>/dev/null || echo "no results (see test.log)"
  if grep -q $'^FAIL\t' "$OUT/results.tsv" 2>/dev/null; then STATUS=1; fi
  [ -s "$OUT/results.tsv" ] || STATUS=1
  if [ "$STATUS" -ne 0 ]; then
    grep -E "error:|XCTAssert|Failing tests|Test Case .* failed" "$OUT/test.log" | sed "s#$ROOT/##" | head -30
    echo "WALK FAILED"
  else
    echo "WALK OK"
  fi
fi

# The audit: Apple's accessibility audit on every surface, light then dark.
# Each line a finding a person would feel; zero is the bar.
rm -f "$OUT/audit.tsv" "$OUT/audit-waived.tsv"
for LOOK in light dark; do
  xcrun simctl ui "$UDID" appearance "$LOOK"
  runner ChintanAudit "audit-$LOOK.log" "$LOOK" || true
done
if [ -f "$OUT/audit.tsv" ]; then
  echo "The audit: $(grep -c . "$OUT/audit.tsv" || true) findings (screen, look, kind, element, word)"
  sort "$OUT/audit.tsv"
  echo "Waived: $(grep -c . "$OUT/audit-waived.tsv" 2>/dev/null || true) (audit-waived.tsv, each with its reason)"
else
  echo "The audit: did not run (see audit-light.log)"
fi
echo "Pictures:"
ls "$OUT"/shots/*.png 2>/dev/null || true
exit "$STATUS"

#!/bin/bash
# The house's eyes on chintan, the private app, run on the Mac that builds it:
# build for the simulator (incremental, one derived-data folder kept between
# looks), launch each look against a stand-in house on this Mac (standin.py:
# frozen bodies, invented people, three open-access paintings), photograph it
# in light and dark with the clock at 9:41. Prints the picture paths; exits 1
# with the errors when the build fails. The real house is never asked, so a
# plate reads the same whenever it is taken and holds nothing of his life.
#
#   bash Chintan/scripts/see.sh OUTDIR [look ...]
#
# With no look named, the fixed set of plates:
#   home            Home on a typical day: the line, three rows, the label
#   home@long       a line of four lines, long rows, a long painting title
#   home@empty      no thing for today, nobody new in the book
#   home@away       the house out of reach a day later: the kept copy, its day said
#   home@pale       Home over a pale painting
#   home@dark       Home over a dark painting
#   home@line       the line opened on its plaque, with its marks
#   home@label      the painting's label held: the museum's card, keep, Settings
#   home@alone      the painting alone
#   home@saved      the painting as a hold saves it to Photos, the museum's
#                   card lettered bottom right; @saved-pale and @saved-dark
#                   the same over a pale and a dark work
#   home@old        a house without the one answer: Home from its older doors
#   letter          the letter's masthead
#   letter@deep     a long piece (a talk)
#   letter@picks    a run of short picks
#   letter@picture  a piece with a picture on a white ground, its sources
#                   named at length under it
#   letter@x        a post, its own line breaks kept as paragraphs
#   letter@end      the letter's end: the colophon and the way to the one before
#   letter@marks    a pick marked more and kept, the row's second half open
#   letter@place    the letter reopened where he left it
#   book            the guest book
#   book@person     one person's visits
#   book@nobody     the book with nobody new: Home's own sentence, the
#                   earlier people still beneath it
#   thing           a thing off the board as its notice opens it; @late past
#                   its day with its reasons, @gone no longer on the board
#   settings        the Settings sheet
#   home+large      Home at the largest standard text size
#   letter@deep+large   the long piece at the largest standard text size
# Any look takes +large; the size goes back to normal after it.
# Any other NAME@WORD launches Home with `--open WORD`; settings@senses,
# settings@motion, settings@apps and settings@foot open the sheet there;
# settings@watching and @watching-1 are the senses with Where you are told
# always and three places, or one, watched.
#
#   bash Chintan/scripts/see.sh --signed OUTDIR ...  signed to run locally, so the app
#                                                    has a Keychain in the simulator
#   bash Chintan/scripts/see.sh --walk [OUTDIR]      the walk instead (walk.sh)
#   bash Chintan/scripts/see.sh --wall [--build] OUTDIR   the Mac wall instead (wall.sh)
#   bash Chintan/scripts/see.sh --widget OUTDIR      the widget (widget.sh)
#   bash Chintan/scripts/see.sh --places OUTDIR      the watched places (places.sh)
#
# Beside each plate, NAME-MODE.asked lists what that launch asked the house,
# so a look can prove Home is one call.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
case "${1:-}" in
  --walk) shift; exec bash "$HERE/walk.sh" "$@" ;;
  --wall) shift; exec bash "$HERE/wall.sh" "$@" ;;
  --places) shift; exec bash "$HERE/places.sh" "$@" ;;
  --widget) shift; exec bash "$HERE/widget.sh" "$@" ;;
esac
if [ "${1:-}" = "--signed" ]; then SEE_SIGN=1; shift; fi
OUT=${1:?usage: see.sh OUTDIR [look ...]}; shift
LOOKS=${*:-home home@long home@empty home@away home@pale home@dark home@line home@label home@alone home@old letter letter@deep letter@picks letter@picture letter@x letter@end letter@marks letter@place book book@person book@nobody thing thing@late thing@gone settings home+large home@long+large letter@deep+large}
ROOT=$(cd "$HERE/../.." && pwd)
DD=${SEE_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/chintan-see}
DEVICE=${SEE_DEVICE:-iPhone 16 Pro}
APPID=Prabhchintan.Chintan
PORT=8799
mkdir -p "$OUT"
LOG="$OUT/build.log"
SIGN=(CODE_SIGNING_ALLOWED=NO)
[ "${SEE_SIGN:-}" = 1 ] && SIGN=(CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER=)
if ! xcodebuild -project "$ROOT/Chintan/Chintan.xcodeproj" -scheme Chintan -configuration Debug \
     -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
     -derivedDataPath "$DD" "${SIGN[@]}" CHINTAN_HOUSE="${CHINTAN_HOUSE:-}" build > "$LOG" 2>&1; then
  # Every error once, by file and line, then the notes around the first few.
  grep -E "error:" "$LOG" | sed "s#$ROOT/##" | sort -u | head -150
  echo "----"
  grep -E -A5 "error:" "$LOG" | sed "s#$ROOT/##" | head -120
  echo "BUILD FAILED"
  exit 1
fi
grep -E "warning:" "$LOG" | grep -F "/Chintan/" | sed "s#$ROOT/##" | sort -u | head -20 || true
UDID=$(xcrun simctl list devices available -j | DEVICE="$DEVICE" python3 -c '
import json, os, sys
for devs in json.load(sys.stdin)["devices"].values():
    for d in devs:
        if d["name"] == os.environ["DEVICE"]:
            print(d["udid"]); raise SystemExit
sys.exit("no simulator called " + os.environ["DEVICE"])')
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
# A clean copy each time: nothing a past look kept is in a plate.
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl uninstall "$UDID" "$APPID" 2>/dev/null || true
xcrun simctl install "$UDID" "$DD/Build/Products/Debug-iphonesimulator/Chintan.app"
xcrun simctl ui "$UDID" content_size large
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 2>/dev/null || true

HEARD="$OUT/standin.heard"
: > "$HEARD"
rm -f "$HEARD".*
python3 -I "$HERE/standin.py" "$PORT" "$HEARD" &
STANDIN=$!
finish() {
  kill "$STANDIN" 2>/dev/null || true
  xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
  xcrun simctl status_bar "$UDID" clear 2>/dev/null || true
  xcrun simctl ui "$UDID" content_size large 2>/dev/null || true
  # The simulator is shut when the look is over: left booted, its test
  # daemon held a whole core for three days and the fan with it (2026-12-30).
  xcrun simctl shutdown "$UDID" 2>/dev/null || true
}
trap finish EXIT
sleep 1

# One launch: the house's address, then whatever the look adds. The day is
# held at the fixtures' own, and the letter read up to the issue before, so
# Home's words do not depend on the day a plate is taken.
launch() {
  local house=$1; shift
  xcrun simctl spawn "$UDID" defaults delete "$APPID" gallery.chosen 2>/dev/null || true
  xcrun simctl launch --terminate-running-process "$UDID" "$APPID" --house "$house" "$@" >/dev/null
}
steer() {  # steer NAME [WORD]: a small file beside the log the stand-in reads
  if [ $# -gt 1 ]; then echo "$2" > "$HEARD.$1"; else rm -f "$HEARD.$1"; fi
}

# Before any plate: yesterday's letter read once, then today's, so the
# phone holds two issues and the newest has one before it.
steer issue 64
launch "127.0.0.1:$PORT" --today 2026-12-25
sleep 8
steer issue 65
launch "127.0.0.1:$PORT" --today 2026-12-25
sleep 8
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true

for mode in light dark; do
  xcrun simctl ui "$UDID" appearance "$mode"
  sleep 2
  HELD=$(xcrun simctl ui "$UDID" appearance)
  [ "$HELD" = "$mode" ] || { echo "the simulator held $HELD, not $mode"; exit 1; }
  for name in $LOOKS; do
    # NAME+large: the same look at the largest standard text size.
    look=${name%+large}
    TEXT=large
    [ "$look" != "$name" ] && TEXT=extra-extra-extra-large
    xcrun simctl ui "$UDID" content_size "$TEXT"
    HOUSE="127.0.0.1:$PORT"
    DAY=2026-12-25
    ARGS=()
    steer home typical
    steer lead cma-137507
    steer nobody
    steer nohome
    case "$look" in
      home) ;;
      home@long) steer home long ;;
      home@empty) steer home empty; steer nobody 1 ;;
      home@pale) steer lead cma-152832 ;;
      home@dark) steer lead rijks-SK-A-4151 ;;
      home@saved-pale) steer lead cma-152832; ARGS=(--open saved) ;;
      home@saved-dark) steer lead rijks-SK-A-4151; ARGS=(--open saved) ;;
      home@old) steer nohome 1 ;;
      home@away) ;;
      letter) ARGS=(--open letter) ;;
      letter@picture) ARGS=(--open letter-lesson) ;;
      letter@place) ARGS=(--open letter -letter.place.65 pick-2) ;;
      letter@*) ARGS=(--open "letter-${look#letter@}") ;;
      book) ARGS=(--open book) ;;
      book@person) ARGS=(--open person) ;;
      book@nobody) steer home empty; steer nobody 1; ARGS=(--open book) ;;
      thing) ARGS=(--row "Return the library books, due back today 📅 $(date +%F)") ;;
      thing@late) ARGS=(--row "Pay the water bill (a late fee after Friday; the account number is on the last letter) 📅 $(date -v-2d +%F)") ;;
      thing@gone) ARGS=(--row "Feed the neighbour's cat 📅 $(date +%F)") ;;
      settings) ARGS=(--settings) ;;
      settings@watching*)
        xcrun simctl privacy "$UDID" grant location-always "$APPID"
        COUNT=3; [ "$look" = settings@watching-1 ] && COUNT=1
        ARGS=(--settings --open senses -where.telling YES -where.watching "$COUNT") ;;
      settings@*) ARGS=(--settings --open "${look#settings@}") ;;
      *@*) ARGS=(--open "${look#*@}") ;;
    esac
    if [ "$look" = home@away ]; then
      # The kept copy first, then the same phone a day on, the house refusing.
      launch "$HOUSE" --today "$DAY" -letter.opened 64
      sleep 6
      HOUSE=127.0.0.1:9
      DAY=2026-12-26
    fi
    : > "$HEARD"
    launch "$HOUSE" --today "$DAY" -letter.opened 64 "${ARGS[@]+"${ARGS[@]}"}"
    sleep "${SEE_WAIT:-7}"
    xcrun simctl io "$UDID" screenshot "$OUT/$name-$mode.png" >/dev/null
    awk '{print $2, $3}' "$HEARD" | sort | uniq -c > "$OUT/$name-$mode.asked"
  done
done
xcrun simctl terminate "$UDID" "$APPID" 2>/dev/null || true
# What the phone kept, by name: the proof of where things are kept.
DATA=$(xcrun simctl get_app_container "$UDID" "$APPID" data)
( cd "$DATA/Library" && find "Application Support" Caches -maxdepth 2 -not -name ".*" 2>/dev/null | sort ) > "$OUT/kept.txt" || true
# A look whose light and dark are one picture, byte for byte, is said so
# (Home is drawn dark in both, its own choice), never passed off as two.
for light in "$OUT"/*-light.png; do
  [ -f "$light" ] || continue
  dark=${light%-light.png}-dark.png
  if [ -f "$dark" ] && cmp -s "$light" "$dark"; then
    echo "ONE PICTURE: $(basename "${light%-light.png}") is drawn the same in light and dark"
  fi
done
echo "BUILD OK, pictures:"
ls "$OUT"/*.png

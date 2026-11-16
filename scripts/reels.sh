#!/bin/bash
# Auto-Modus: Instagram Reels in einem eigenen Chrome-Fenster am rechten Bildschirmrand.
# (In den anderen Modi öffnet der Mod Reels im eingebauten Browser von Claude Desktop.)
# Usage: reels.sh open | close | pause | resume   – das Hook-JSON kommt über stdin.
DIR="$HOME/.claude/reels"
PROFILE="$DIR/chrome-profile"   # eigenes Chrome-Profil, damit der Instagram-Login bleibt
PAUSED="$DIR/paused"
SWITCH="$(cd "$(dirname "$0")/.." && pwd)/switch"   # "off" = aus (/reels aus)
URL="https://www.instagram.com/reels/"
W=500

mkdir -p "$DIR"
grep -Eq '"permission_mode" *: *"auto"' && IS_AUTO=1

is_open() { pgrep -f "user-data-dir=$PROFILE" >/dev/null; }
close_win() { pkill -f "user-data-dir=$PROFILE"; true; }

open_win() {
  [ -n "$IS_AUTO" ] && [ "$(cat "$SWITCH" 2>/dev/null)" != off ] && ! is_open || return
  read SW SH < <(osascript -l JavaScript -e 'ObjC.import("AppKit");var f=$.NSScreen.mainScreen.frame.size;f.width+" "+f.height')
  open -g -na "Google Chrome" --args --user-data-dir="$PROFILE" --app="$URL" \
    --window-size=$W,${SH%.*} --window-position=$(( ${SW%.*} - W )),0 \
    --no-first-run --no-default-browser-check
}

case "$1" in
  open)   rm -f "$PAUSED"; open_win ;;
  close)  rm -f "$PAUSED"; close_win ;;
  pause)  is_open && touch "$PAUSED"; close_win ;;      # Claude wartet auf dich
  resume) [ -f "$PAUSED" ] && rm -f "$PAUSED" && open_win ;;
esac
exit 0

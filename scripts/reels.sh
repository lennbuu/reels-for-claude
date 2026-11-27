#!/bin/bash
# Fallback: Instagram Reels in einem eigenen Chrome-Fenster am rechten Bildschirmrand,
# nur wenn Claude Desktop dem Mod den eingebauten Browser verweigert hat.
# Usage: reels.sh open | close | pause | resume
case "$(uname -s)" in   # Windows (Git Bash): reels.ps1 does the same with Windows tools
  MINGW*|MSYS*|CYGWIN*) exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$(dirname "$0")/reels.ps1")" "$1" ;;
esac
DIR="$HOME/.claude/reels"
PROFILE="$DIR/chrome-profile"   # eigenes Chrome-Profil, damit der Instagram-Login bleibt
PAUSED="$DIR/paused"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SWITCH="$ROOT/switch"     # "off" = aus (/reels off)
BUILTIN="$ROOT/builtin"   # "open" = der Mod hat den eingebauten Browser geöffnet
URL="https://www.instagram.com/reels/"
W=500

mkdir -p "$DIR"

is_open() { pgrep -f "user-data-dir=$PROFILE" >/dev/null; }
close_win() { pkill -f "user-data-dir=$PROFILE"; true; }

open_win() {
  [ "$(cat "$BUILTIN" 2>/dev/null)" != open ] && [ "$(cat "$SWITCH" 2>/dev/null)" != off ] && ! is_open || return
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

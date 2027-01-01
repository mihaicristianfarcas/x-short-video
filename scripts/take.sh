#!/bin/bash
# take.sh <the filming copy's executable> <seconds of its story> raw.mov [its arguments]
# Plays the story once, films it, and says when each thing happened in raw.mov. Also leaves still.png, for the window's buttons.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; app="$1"; seconds="$2"; movie="$3"; shift 3
[[ ! -e "$movie" ]] || { echo "$movie is already there" >&2; exit 1; }
work="$(mktemp -d)"; pid=""
trap 'exec 3>&- 2>/dev/null || true; [[ -z "$pid" ]] || kill "$pid" 2>/dev/null || true; rm -rf "$work"' EXIT
[[ -x "$here/record" && "$here/record" -nt "$here/record.swift" && "$here/record" -nt "$here/Film.swift" ]] || swiftc -O "$here/Film.swift" "$here/record.swift" -o "$here/record" 2>"$work/build" || { cat "$work/build" >&2; exit 1; }
mkfifo "$work/in"; mkdir -p "$work/home/Library/Application Support"
# Its own home folder, so it can't touch what the real app keeps. Settings (UserDefaults) go by bundle ID, so give it its own.
CFFIXED_USER_HOME="$work/home" "$app" "$@" < "$work/in" > "$work/out" 2> "$work/err" & pid=$!
exec 3> "$work/in"
# Another program's output has no event to wait for here, so this looks ten times a second, for ten seconds at most.
waits() { # <what> <in which output> <whose process>
  for _ in $(seq 100); do grep -q "$1" "$2" 2>/dev/null && return; kill -0 "$3" 2>/dev/null || break; sleep 0.1; done
  echo "nothing said \"${1#^}\"" >&2; cat "$work/err" "$2" >&2; exit 1
}
waits '^window' "$work/out" "$pid"; window="$(awk '/^window/{print $2; exit}' "$work/out")"
screencapture -x -o -l"$window" "$(dirname "$movie")/still.png"
"$here/record" "$window" "$(echo "$seconds + 1" | bc)" "$movie" > "$work/film" & filming=$!
waits '^first' "$work/film" "$filming"; sleep 0.4; echo go >&3
wait "$filming"; tail -n 1 "$work/film"
awk 'NR == FNR { if ($1 == "first") first = $2; next } $1 ~ /^[0-9.]+$/ { $1 = sprintf("%.3f", $1 - first); print }' "$work/film" "$work/out"

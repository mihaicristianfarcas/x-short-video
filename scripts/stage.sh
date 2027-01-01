#!/bin/bash
# Films an app on screen, with the real pointer. Builds stage.swift when it has to.
#   stage.sh <bundle or process ID> list                 what is in its window, and where. nothing comes to the front
#   stage.sh <bundle or process ID> still out.png        its window as it will be in the film. nothing comes to the front
#   stage.sh <bundle or process ID> story.txt raw.mov    the take. it has the screen and the pointer until it ends
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
if [[ ! -x "$here/stage" || "$here/stage.swift" -nt "$here/stage" || "$here/Film.swift" -nt "$here/stage" ]]; then
  log="$(mktemp)"; swiftc -O -swift-version 6 "$here/Film.swift" "$here/stage.swift" -o "$here/stage" 2> "$log" || { cat "$log" >&2; rm -f "$log"; exit 1; }; rm -f "$log"
fi
exec caffeinate -d "$here/stage" "$@"

#!/bin/bash
# Runs in the macOS VM: mirrors the host's repo, keeps mirroring in the
# background and starts the app on the iPhone. Press r in this terminal for
# a hot reload after saving on the host (the mirror follows within a
# second), R for a hot restart. Extra arguments go to `flutter run`
# (e.g. -d <device id>, --release).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LOCAL="${STASH_LOCAL:-$HOME/StashTube}"

"$HERE/sync.sh"
"$HERE/sync.sh" --watch >/tmp/stash-sync.log 2>&1 &
SYNC=$!
trap 'kill $SYNC 2>/dev/null' EXIT

cd "$LOCAL"
flutter pub get --enforce-lockfile
flutter run "$@"

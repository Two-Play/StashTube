#!/bin/bash
# Runs in the macOS VM (quickemu, see tool/ios_vm/README.md): mounts the
# repo the Linux host shares over 9p and mirrors it into a local copy, where
# Flutter builds. Building on the share itself is slow, and `flutter pub get`
# there would overwrite the host's .dart_tool (absolute Linux paths).
#
#   tool/ios_vm/sync.sh          mirror once
#   tool/ios_vm/sync.sh --watch  keep mirroring on every change (fswatch)
set -euo pipefail

TAG="${STASH_SHARE_TAG:-Public-philippe}"
SHARE="/Volumes/$TAG"
LOCAL="${STASH_LOCAL:-$HOME/StashTube}"

if [ ! -d "$SHARE/lib" ]; then
  echo "Mounting the host's repo ($TAG)..."
  sudo mount_9p "$TAG"
fi

mirror() {
  # Everything the host builds or resolves for itself stays out; the
  # local copy keeps its own (macOS paths, Pods, build output).
  rsync -a --delete \
    --exclude .git/ --exclude build/ --exclude .dart_tool/ \
    --exclude ios/Pods/ --exclude ios/.symlinks/ --exclude ios/Flutter/ephemeral/ \
    --exclude ios/Flutter/Generated.xcconfig --exclude ios/Flutter/flutter_export_environment.sh \
    --exclude .flutter-plugins --exclude .flutter-plugins-dependencies \
    --exclude coverage/ --exclude android/.gradle/ --exclude '.idea/' \
    "$SHARE/" "$LOCAL/"
}

mirror
echo "Mirrored to $LOCAL"

if [ "${1:-}" = "--watch" ]; then
  command -v fswatch >/dev/null || { echo "brew install fswatch"; exit 1; }
  echo "Watching for changes (Ctrl-C ends)..."
  fswatch -o -l 0.5 -e '/build/' -e '/\.dart_tool/' -e '/\.git/' "$SHARE/lib" "$SHARE/assets" "$SHARE/ios" "$SHARE/pubspec.yaml" "$SHARE/pubspec.lock" \
    | while read -r _; do mirror; echo "$(date +%T) synced"; done
fi

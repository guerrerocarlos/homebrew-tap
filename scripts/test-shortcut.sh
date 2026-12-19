#!/bin/bash
# Run only on a clean macOS Actions runner with the candidate tap checked out.
set -euo pipefail
: "${RUNNER_TEMP:?Requires a clean runner}"
name="$1"
case "$name" in
  iphone-photo-backup) app="iPhone Photos Backup.app"; icon=AppIcon.icns ;;
  drive-speed) app="Drive Speed.app"; icon=DriveSpeed.icns ;;
  drive-viewer) app="Drive Viewer.app"; icon=DriveViewer.icns ;;
  storage-saver-studio) app="Storage Saver Studio.app"; icon=AppIcon.icns ;;
  *) exit 2 ;;
esac
formula="guerrerocarlos/tap/$name"
link="/Applications/$app"
test ! -e "$link"
test ! -L "$link"
brew trust --formula "$formula"
brew install "$formula"
brew test "$formula"
test ! -e "$link"
test ! -L "$link"
"$name"
for attempt in {1..30}; do
  if [[ -L "$link" ]]; then break; fi
  sleep 1
done
test -L "$link"
test "$(readlink "$link")" = "$(brew --prefix)/opt/$name/$app"
test "$link" -ef "$(brew --prefix "$name")/$app"
test -s "$link/Contents/Resources/$icon"

if [[ "$name" == iphone-photo-backup ]]; then exit 0; fi

# Verify the old cask still manages its own link for existing installations.
mv "$link" "$RUNNER_TEMP/$name-first-launch.app"
brew trust --cask "$formula-app"
brew install --cask "$formula-app"
test -L "$link"
test "$link" -ef "$(brew --prefix)/opt/$name/$app"
brew uninstall --cask "$formula-app"
test ! -L "$link"

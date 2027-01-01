#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
APP="$PWD/build/Codex Pulse.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/modules
cp mac/Info.plist "$APP/Contents/"
cp plugins/codex-pulse/assets/pulse.png shared/ui.json shared/prompts.json vendor/ModelTrace/LICENSE vendor/ModelTrace/*.json vendor/ModelTrace/*.mjs "$APP/Contents/Resources/"
export MACOSX_DEPLOYMENT_TARGET=13.0
ICON=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' "$APP/Contents/Info.plist")
cp "mac/Resources/$ICON" "$APP/Contents/Resources/"
test -s "$APP/Contents/Resources/$ICON"
xcrun swiftc -module-cache-path "$PWD/build/modules" -O mac/*.swift -o "$APP/Contents/MacOS/CodexPulse"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
"$APP/Contents/MacOS/CodexPulse" --test-bank
echo "$APP"

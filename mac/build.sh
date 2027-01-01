#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
APP="$PWD/build/Codex Pulse.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/modules
cp mac/Info.plist "$APP/Contents/"
cp plugins/codex-pulse/assets/pulse.png shared/ui.json shared/prompts.json LICENSE NOTICE vendor/ModelTrace/*.json vendor/ModelTrace/*.mjs "$APP/Contents/Resources/"
cp vendor/ModelTrace/guard.js vendor/Dubias/detector.js vendor/Dubias/shared_detector.bin shared/single.js "$APP/Contents/Resources/"
cp vendor/Dubias/LICENSE "$APP/Contents/Resources/Dubias-LICENSE"
cp vendor/ModelTrace/LICENSE "$APP/Contents/Resources/ModelTrace-LICENSE"
export MACOSX_DEPLOYMENT_TARGET=13.0
ICON=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' "$APP/Contents/Info.plist")
cp "mac/Resources/$ICON" "$APP/Contents/Resources/"
test -s "$APP/Contents/Resources/$ICON"
if [ "${PULSE_UNIVERSAL:-0}" = 1 ]; then
    for arch in arm64 x86_64; do
        xcrun swiftc -module-cache-path "$PWD/build/modules" -O -target "$arch-apple-macosx13.0" mac/*.swift -o "build/CodexPulse-$arch"
    done
    lipo -create build/CodexPulse-arm64 build/CodexPulse-x86_64 -output "$APP/Contents/MacOS/CodexPulse"
else
    xcrun swiftc -module-cache-path "$PWD/build/modules" -O mac/*.swift -o "$APP/Contents/MacOS/CodexPulse"
fi
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
"$APP/Contents/MacOS/CodexPulse" --test-bank
echo "$APP"

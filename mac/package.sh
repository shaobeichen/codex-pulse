#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
app="$PWD/build/Codex Pulse.app"
image="$PWD/build/Codex-Pulse.dmg"
lipo "$app/Contents/MacOS/CodexPulse" -verify_arch arm64 x86_64
codesign --verify --strict "$app"
stage=$(mktemp -d "$PWD/build/dmg.XXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/Codex Pulse.app"
ln -s /Applications "$stage/Applications"
cp mac/First-Open.txt "$stage/首次打开 · First Open · 初回起動.txt"
hdiutil create -ov -volname "Codex Pulse" -srcfolder "$stage" -fs HFS+ -format UDZO "$image"
hdiutil verify "$image"

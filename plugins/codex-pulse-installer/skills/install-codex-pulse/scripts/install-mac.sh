#!/bin/sh
set -eu
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH
umask 077
url='https://github.com/shaobeichen/codex-pulse/releases/download/v0.7.6/Codex-Pulse.dmg'
expected='aefe91a1f271755acee5ba11144475ba172af30eabfd5daaba08f285cfc2766a'
case "${1:-}" in
    --check-only|'') ;;
    *) exit 2 ;;
esac
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]; then
    echo 'macOS 13 or later is required.' >&2
    exit 1
fi
dest="$HOME/Applications/Codex Pulse.app"
if [ -z "${1:-}" ]; then
    for existing in "$dest" "/Applications/Codex Pulse.app"; do
        if [ -e "$existing" ] || [ -L "$existing" ]; then
            echo "Already present, nothing changed: $existing" >&2
            exit 3
        fi
    done
fi
work=$(mktemp -d "${TMPDIR:-/tmp}/pulse.XXXXXXXX")
mounted=0
cleanup() {
    if [ "$mounted" = 1 ]; then
        hdiutil detach "$work/volume" -quiet || return
    fi
    rm -rf "$work"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 --max-time 180 "$url" -o "$work/Pulse.dmg"
echo "$expected  $work/Pulse.dmg" | LC_ALL=C shasum -a 256 -c -
mkdir "$work/volume"
hdiutil attach -readonly -nobrowse -mountpoint "$work/volume" "$work/Pulse.dmg" -quiet
mounted=1
app="$work/volume/Codex Pulse.app"
codesign --verify --strict "$app"
test "$(readlink "$work/volume/Applications")" = /Applications
if [ "${1:-}" = --check-only ]; then
    test -s "$app/Contents/Resources/LICENSE"
    test -s "$app/Contents/Resources/ModelTrace-LICENSE"
    test -s "$app/Contents/Resources/Dubias-LICENSE"
    test -s "$work/volume/首次打开 · First Open · 初回起動.txt"
    ditto "$app" "$work/Test.app"
    codesign --verify --strict "$work/Test.app"
    "$work/Test.app/Contents/MacOS/CodexPulse" --test-bank
    exit 0
fi
mkdir -p "$HOME/Applications"
mkdir "$dest"
ditto "$app" "$dest"
codesign --verify --strict "$dest"
echo "Installed: $dest"
open "$dest"

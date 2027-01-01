#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/modules
cp shared/ui.json shared/prompts.json plugins/codex-pulse/assets/pulse.png build/
unset PULSE_LANGUAGE
xcrun swiftc -module-cache-path "$PWD/build/modules" $(find mac -maxdepth 1 -name '*.swift' ! -name main.swift) tests/PreferencesTests.swift -o build/PreferencesTests
build/PreferencesTests "$@"

#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/modules
xcrun swiftc -module-cache-path "$PWD/build/modules" mac/Strings.swift mac/Conversation.swift mac/Assessment.swift mac/Monitor.swift mac/Placement.swift mac/Probe.swift tests/MacTests.swift -o build/MacTests
cp plugins/codex-pulse/assets/pulse.png shared/ui.json shared/prompts.json vendor/ModelTrace/unified_bank.json vendor/ModelTrace/fingerprint-core.mjs build/
PULSE_LANGUAGE=zh build/MacTests
xcrun swiftc -module-cache-path "$PWD/build/modules" mac/MenuBarIcon.swift tests/MenuBarIconTests.swift -o build/MenuBarIconTests
build/MenuBarIconTests
sh mac/test-preferences.sh
python3 -m unittest discover -s tests -v

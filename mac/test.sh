#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/modules
xcrun swiftc -module-cache-path "$PWD/build/modules" mac/Conversation.swift mac/Assessment.swift mac/Monitor.swift mac/Placement.swift mac/Probe.swift tests/MacTests.swift -o build/MacTests
cp shared/prompts.json vendor/ModelTrace/unified_bank.json vendor/ModelTrace/fingerprint-core.mjs build/
build/MacTests
python3 -m unittest discover -s tests -v

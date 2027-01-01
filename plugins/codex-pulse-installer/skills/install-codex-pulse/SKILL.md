---
name: install-codex-pulse
description: Install the Codex Pulse desktop badge when the user explicitly asks to install it on this Mac or Windows PC. 安装 Codex Pulse 桌面浮标。Codex Pulse デスクトップ版をインストール。
---

Install only when the user asks for installation. For a question about installation, explain the steps without executing them. Run locally on the target Mac or Windows PC. Respond in the user's language.

1. Explain that the installer downloads the pinned desktop source from shaobeichen/codex-pulse on GitHub, verifies it, installs for the current user and launches the app. The app reads local Codex session logs. The Mac build is locally signed and not notarized. No separate monitoring plugin is needed.
2. Check the platform and prerequisites. macOS 13+ needs Apple Command Line Tools (including Python 3). Windows 10/11 needs Python 3.10+ with Tk. Node.js 22+ is optional for Windows fingerprint scoring. If a dependency is missing, describe it. Do not install unrelated software.
3. Resolve `scripts/install.py` relative to this SKILL.md. On macOS run `/usr/bin/python3 -I "<absolute script path>"`. On Windows run `py -3 -I "<absolute script path>"` or use the installed Python 3 interpreter. Use the host's normal approval flow for network, user application directories and app launch. Never bypass checksum or OS permission checks.
4. Check the exit status and reported location. Report any existing installation without overwriting it. On success tell the user to open a local Codex chat and look for the badge by the model picker. The installer plugin can be disabled after setup. Do not install the legacy Hooks plugin, change accessibility permissions, send messages or initiate probes.

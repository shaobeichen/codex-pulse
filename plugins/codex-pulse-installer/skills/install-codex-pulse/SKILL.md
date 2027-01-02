---
name: install-codex-pulse
description: Install the Codex Pulse desktop badge when the user explicitly asks to install it on this Mac or Windows PC. 安装 Codex Pulse 桌面浮标。Codex Pulse デスクトップ版をインストール。
---

Only install on explicit request. For questions give instructions only. Work on the target computer and respond in the user's language.

1. Explain briefly that this installs a standalone app from the official shaobeichen/codex-pulse GitHub release for the current user. It reads local Codex session logs. On Mac, Open at Login is on by default and can be unchecked by right-clicking the white menu bar icon. Accessibility is optional. The Mac build is ad hoc signed and not notarized. Windows Setup is unsigned. Neither platform needs separate developer tools.
2. Resolve the script relative to this SKILL.md. On macOS 13+ run `/bin/sh "<absolute path>/scripts/install-mac.sh"`. On Windows 10/11 x64 run `powershell.exe -NoProfile -File "<absolute path>\scripts\install-windows.ps1"` and explain in the user’s language that the first dialog offers 简体中文, English and 日本語. Ask the user to choose their preferred language and finish Setup. If already installed, report that no changes were made. To switch language or update, advise quitting Pulse and manually running the official Windows EXE again. The scripts check a pinned SHA-256 digest before opening the package.
3. Use normal approvals for downloading, installation and launch. Do not overwrite existing apps, disable security checks, change accessibility permissions or bypass execution policy. If a system policy prevents running a script, offer the direct download from https://github.com/shaobeichen/codex-pulse/releases/tag/v0.7.8 instead. Stop on a checksum failure.
4. Check the exit status and reported location. Distinguish installation from successful launch. Tell the user where to open the app, then look to the left of the model name in a local Codex chat. The installer plugin may now be disabled. Do not install hooks, send messages or start model tests.

On Mac only, if Gatekeeper specifically says Apple cannot verify the developer or check the app, explain that the build is not notarized. If the user trusts the verified official release, guide them to Apple menu → System Settings → Privacy & Security → Security → Codex Pulse → Open Anyway. Let the user make the decision. Do not change global security settings. Stop on reports of damage or malware. Do not give these macOS instructions on Windows.

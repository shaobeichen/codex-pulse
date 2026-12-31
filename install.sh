#!/bin/sh
# Register the checkout and install the package. Review hooks in Codex separately.
set -eu
cd "$(dirname "$0")"
cli=$(command -v codex || true)
if [ -z "$cli" ]; then
    cli="/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex"
fi
if [ ! -x "$cli" ]; then
    echo "请先安装带 plugin 命令的 Codex CLI。" >&2
    exit 1
fi
python3 -I -S -c 'import sqlite3, sys; sys.exit(0 if sys.version_info >= (3, 9) else "需要 Python 3.9+")'
"$cli" plugin marketplace add "$PWD"
"$cli" plugin add codex-pulse@pulse-local
echo '请打开 Codex 设置 → Hooks，或在 CLI 输入 /hooks，核对并信任 Pulse 的四个钩子后新开对话。'

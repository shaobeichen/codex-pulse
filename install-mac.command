#!/bin/sh
set -eu
cd "$(dirname "$0")"
if ! xcrun --find swiftc >/dev/null 2>&1; then
    echo '请先运行 xcode-select --install 安装 Apple 命令行工具。' >&2
    exit 1
fi
DEST="${PULSE_INSTALL_DIR:-$HOME/Applications}"
APP="$DEST/Codex Pulse.app"
if [ -e "$APP" ]; then
    echo "安装位置已有 Codex Pulse，未更改 $APP" >&2
    exit 1
fi
sh mac/build.sh
mkdir -p "$DEST"
ditto "build/Codex Pulse.app" "$APP"
codesign --verify --strict "$APP"
echo "已安装到 $APP"
if [ "${PULSE_NO_OPEN:-0}" != 1 ]; then
    open "$APP"
fi

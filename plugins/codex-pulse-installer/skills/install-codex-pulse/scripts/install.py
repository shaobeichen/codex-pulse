"""Install the pinned desktop version only when the user invokes this skill."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from urllib.request import urlopen
import zipfile

COMMIT = "923e86711295434acfda768551b93656b9f460c4"
SHA256 = "e1daad733e5240ae96517df2cc006caa8c7c5e8f0df6fb890bea416a599da317"
URL = f"https://github.com/shaobeichen/codex-pulse/archive/{COMMIT}.zip"


def unpack(archive, folder):
    if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
        raise ValueError("Unexpected source checksum. Nothing was installed.")
    with zipfile.ZipFile(archive) as source:
        source.extractall(folder)
    return folder / ("codex-pulse-" + COMMIT)


def main():
    if sys.platform == "darwin":
        destination = Path(os.environ.get("PULSE_INSTALL_DIR") or Path.home() / "Applications") / "Codex Pulse.app"
    elif sys.platform == "win32":
        if sys.version_info < (3, 10):
            raise SystemExit("Install Python 3.10+ with Tk first.")
        import tkinter
        destination = Path(os.environ["LOCALAPPDATA"]) / "Programs" / "Codex Pulse"
    else:
        raise SystemExit("A local macOS or Windows desktop is required.")
    if destination.exists() or destination.is_symlink():
        raise SystemExit(f"Already exists. No files changed: {destination}")
    with tempfile.TemporaryDirectory(prefix="codex-pulse-") as work:
        archive = Path(work) / "source.zip"
        with urlopen(URL, timeout=60) as stream, archive.open("wb") as out:
            shutil.copyfileobj(stream, out)
        src = unpack(archive, Path(work))
        if sys.platform == "darwin":
            subprocess.run(["/bin/sh", "install-mac.command"], cwd=src, check=True)
        else:
            shutil.copytree(src, destination)
            if os.environ.get("PULSE_NO_OPEN") != "1":
                os.startfile(str(destination / "Codex-Pulse-Windows.cmd"))
    print(f"Installed Codex Pulse at {destination}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Codex Pulse installation failed: {error}")

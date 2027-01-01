import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "plugins" / "codex-pulse-installer"
SKILL = PLUGIN / "skills" / "install-codex-pulse"


class InstallerTest(unittest.TestCase):
    def test_marketplace_entry_is_skill_only(self):
        marketplace = json.loads((ROOT / ".agents/plugins/marketplace.json").read_text("utf8"))
        matches = [entry for entry in marketplace["plugins"] if entry["name"] == PLUGIN.name]
        self.assertEqual(len(matches), 1)
        self.assertEqual(ROOT / matches[0]["source"]["path"], PLUGIN)
        manifest = json.loads((PLUGIN / "plugin.json").read_text("utf8"))
        legacy = json.loads((PLUGIN / ".codex-plugin/plugin.json").read_text("utf8"))
        self.assertEqual(manifest["name"], PLUGIN.name)
        self.assertEqual(manifest["version"], legacy["version"])
        self.assertEqual(manifest["extensions"]["com.openai"], {"interface":legacy["interface"]})
        self.assertTrue((PLUGIN / legacy["interface"]["logo"]).is_file())
        self.assertTrue((SKILL / "SKILL.md").is_file())
        for name in ("hooks", "mcp.json", ".mcp.json"):
            self.assertFalse((PLUGIN / name).exists())

    def test_installer_urls_and_checksums(self):
        version = json.loads((PLUGIN / "plugin.json").read_text("utf8"))["version"]
        for source, asset in (("install-mac.sh", "Codex-Pulse.dmg"),
                              ("install-windows.ps1", "Codex-Pulse-Setup.exe")):
            script = (SKILL / "scripts" / source).read_text("utf8")
            self.assertIn(f"https://github.com/shaobeichen/codex-pulse/releases/download/v{version}/{asset}", script)
            self.assertRegex(script, r"expected\s*=\s*'[0-9a-f]{64}'")
            for readme in ROOT.glob("README*.md"):
                self.assertIn("releases/latest/download/" + asset, readme.read_text("utf8"))

    @unittest.skipUnless(sys.platform == "darwin", "Uses macOS shasum")
    def test_reject_unexpected_disk_image(self):
        # Run the real download/check sequence with a deliberately wrong payload.
        source = (SKILL / "scripts/install-mac.sh").read_text("utf8")
        start = source.index("curl --proto")
        end = source.index("mkdir ", start)
        script = source[:start] + 'echo unexpected > "$work/Pulse.dmg"\n' + source[source.index("echo \"$expected", start):end] + "exit 0\n"
        result = subprocess.run(["/bin/sh", "-s", "--", "--check-only"], input=script,
                                text=True, capture_output=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FAILED", result.stdout)

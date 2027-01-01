import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "plugins" / "codex-pulse-installer"
SKILL = PLUGIN / "skills" / "install-codex-pulse"
spec = importlib.util.spec_from_file_location("installer", SKILL / "scripts" / "install.py")
installer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(installer)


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

    def test_reject_unexpected_archive_before_extracting(self):
        with tempfile.TemporaryDirectory() as temp:
            archive = Path(temp) / "source.zip"
            archive.write_bytes(b"unexpected")
            with self.assertRaisesRegex(ValueError, "checksum"):
                installer.unpack(archive, Path(temp) / "target")
            self.assertFalse((Path(temp) / "target").exists())

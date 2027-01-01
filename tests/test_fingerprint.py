import hashlib
import json
from pathlib import Path
import shutil
import unittest

from windows.monitor import score

ROOT = Path(__file__).resolve().parents[1]


class FingerprintTest(unittest.TestCase):
    def test_pinned_assets(self):
        spec = json.loads((ROOT / "vendor/Dubias/provenance.json").read_text("utf8"))
        paths = spec["bundled"].copy()
        for source in ("scripts/fingerprint-core.mjs", "assets/unified_bank.json"):
            paths["vendor/ModelTrace/" + Path(source).name] = spec["inputs"]["modeltrace-guard/" + source]
        for name, digest in paths.items():
            self.assertEqual(hashlib.sha256((ROOT / name).read_bytes()).hexdigest(), digest, name)
        self.assertEqual(paths["vendor/Dubias/shared_detector.bin"], spec["inputs"]["dubias/data/shared_detector.bin"])

    @unittest.skipUnless(shutil.which("node"), "Node.js is required for fingerprint scoring")
    def test_single_against_upstream(self):
        cases = json.loads((ROOT / "tests/fingerprint.json").read_text("utf8"))
        for case in cases:
            with self.subTest(label=case["label"]):
                result = score({k:case[k] for k in ("text","model","count")})
                expected = case["result"].copy()
                if "weight" in expected:
                    self.assertAlmostEqual(result.pop("weight"), expected.pop("weight"), places=9)
                self.assertEqual(result, expected)

    @unittest.skipUnless(shutil.which("node"), "Node.js is required for fingerprint scoring")
    def test_full_check_against_upstream(self):
        cases = json.loads((ROOT / "tests/triples.json").read_text("utf8"))
        for case in cases:
            with self.subTest(verdict=case["result"]):
                result = score(case["input"])
                expected = case["result"].copy()
                if "weight" in expected:
                    self.assertAlmostEqual(result.pop("weight"),expected.pop("weight"),places=9)
                self.assertEqual(result,expected)
        invalid = cases[0]["input"]
        invalid["samples"][0]["text"] = "Not an array"
        self.assertEqual(score(invalid),{"error":"retry"})

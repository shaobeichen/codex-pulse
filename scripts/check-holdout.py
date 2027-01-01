"""Inspect a pinned public Dubias report. No model requests or access to local chats.

Run python3 scripts/check-holdout.py [downloaded-report.json].
"""
import hashlib
import json
from pathlib import Path
import sys
from urllib.request import urlopen

COMMIT = "fec1f13a4a747eddbe6b787dd07d4d70a6eb5c08"
URL = f"https://raw.githubusercontent.com/Ikaleio/dubias/{COMMIT}/holdout/report/latest.json"
SHA256 = "a07456270c6cf3fe352917df40093a4196251d62bdf32f7c13adee56e0d9d214"
PAIR = ("gpt-6.2-sol", "gpt-6.3-astra")


def summarize(data):
    if hashlib.sha256(data).hexdigest() != SHA256:
        raise ValueError("Expected the unmodified report from " + URL)
    groups = json.loads(data)["groups"]
    for label in PAIR:
        other = next(name for name in PAIR if name != label)
        rows = [g for g in groups if g["model"] == label and g["complete"]]
        for group in rows:
            result = group["result"]
            print(group["id"], "first pass:", group["first_pass"]["prediction"],
                  "complete:", result["prediction"], f'{result["top1_probability"]:.2%}',
                  "insufficient:", result["evidence"]["insufficient"])
        count = sum(g["result"]["prediction"] == other for g in rows)
        print(f"{label} -> {other}: {count}/{len(rows)} complete groups")
    print("First pass and complete results share data. These counts do not estimate live error rates.")


if __name__ == "__main__":
    if len(sys.argv) == 2:
        summarize(Path(sys.argv[1]).read_bytes())
    else:
        with urlopen(URL, timeout=20) as report:
            summarize(report.read())

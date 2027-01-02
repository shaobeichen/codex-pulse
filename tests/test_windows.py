import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import string
import unittest

from windows.monitor import Batch, PROMPTS, Reader, Session, numbers, t, TEMPLATES, TRANSLATIONS


class WindowsMonitor(unittest.TestCase):
    def test_languages(self):
        for key, values in TRANSLATIONS.items():
            self.assertEqual(set(values), {"en","ja","zh"}, key)
            formats = set()
            for value in values.values():
                self.assertTrue(value.strip(), key)
                fields = [field for _,field,_,_ in string.Formatter().parse(value) if field is not None]
                formats.add(tuple(sorted(fields)))
            self.assertEqual(len(formats), 1, key)

    def test_scope_and_duplicates(self):
        batch = Batch()
        def fake(items):
            return {"ranking":[["demo", .9]], "accepted":None}
        batch.align(("a","high","local"), 1000)
        first = json.dumps([1]*307)
        batch.add(307,first,fake)
        batch.add(319,first,fake)
        self.assertEqual(batch.next_size(),319)
        self.assertEqual(t("duplicate"),batch.warning)
        for invalid in ("{}", "[1]", json.dumps([True]*319),json.dumps([356]*319)):
            batch.add(319,invalid,fake)
            self.assertEqual(len(batch.samples),1)
        batch.align(("a","low","local"),1001)
        self.assertEqual(batch.samples,{})
        batch.add(307,first,fake)
        batch.align(("a","low","local"),2801)
        self.assertEqual(batch.ranking,[])

    def test_session(self):
        s = Session()
        s.ingest({"type":"turn_context","payload":{"turn_id":"a","model":"a","effort":"high"}})
        s.prompt("只输出 JSON 数组。")
        s.finish("{}",None)
        self.assertIn("JSON",s.problem)
        s.begin("b")
        s.prompt("草稿 " + numbers(307))
        self.assertEqual(s.expected,307)
        s.prompt("普通请求")
        self.assertIsNone(s.expected)
        s.settings({"model":"b"})
        self.assertEqual(s.notice, "changed")

    def test_translated_notices_survive_format_check(self):
        from unittest.mock import patch
        for lang in ("en", "zh", "ja"):
            with self.subTest(lang=lang), patch("windows.monitor.LANG", lang):
                s = Session()
                s.begin("a")
                s.prompt("Return only JSON.")
                s.ingest({"type":"compacted", "payload":{}})
                s.finish("{}", None)
                self.assertEqual(s.status()[2], TRANSLATIONS["compact"][lang])
                s.begin("b")
                s.finish("", None)
                self.assertEqual(s.status()[2], TRANSLATIONS["empty"][lang])
                s.begin("c")
                s.ingest({"type":"event_msg","payload":{"type":"turn_aborted"}})
                self.assertEqual(s.status()[2], TRANSLATIONS["error"][lang])

    def test_grades_and_locale(self):
        s = Session()
        for lang in ("zh","en","ja"):
            s.prompt(numbers(319,lang))
            self.assertEqual(s.expected,319)
        s.prompt("JSON 配列だけを返してください。")
        self.assertEqual(s.rules, {"json":"array"})
        s.prompt("JSON の例を見せてください。")
        self.assertFalse(s.rules)
        for i,level in enumerate(["caution","risk"]):
            s.begin(str(i))
            s.prompt("Return only JSON.")
            s.finish("oops",None)
            self.assertEqual(s.status()[1], t(level))
        s.begin("3")
        s.prompt("Return only JSON.")
        s.finish("[]",None)
        self.assertEqual(s.status()[1],t("clear"))

    def test_partial_log(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)/"rollout-123456.jsonl"
            r = Reader()
            p.write_bytes(b'{"type":"turn_context","payload":{"turn_id":"test","model":"model-a"}}')
            self.assertEqual(r.update(p).model,"")
            with p.open("ab") as f:
                f.write(b"\n")
            self.assertEqual(r.update(p).model,"model-a")
            p.write_bytes(b'{"type":"compacted","payload":{}}\n')
            self.assertEqual(r.update(p).compactions,1)
            self.assertFalse(r.session.model)

    def test_shared_rankings(self):
        exe = shutil.which("node.exe" if os.name == "nt" else "node")
        if not exe or int(subprocess.check_output([exe,"-v"])[1:].split(b".")[0]) < 22:
            self.skipTest("Requires Node.js 22+")
        s = Session()
        for i,n in enumerate(PROMPTS["counts"]):
            s.begin(str(i))
            s.prompt(numbers(n))
            s.finish(json.dumps([(j*37+i)%355+1 for j in range(n)]),None)
            self.assertEqual(len(s.batch.samples),i+1)
            self.assertFalse(s.checked)
            self.assertEqual(s.status()[0], "#087951")
            self.assertEqual("%" in s.identity()[1], i == 2)
        self.assertEqual(len(s.batch.ranking),1)
        self.assertEqual(s.batch.ranking[0][0],"gpt-6.2-sol")
        self.assertAlmostEqual(s.batch.ranking[0][1],.988914,places=5)
        self.assertEqual(t("weak"),s.batch.warning)
        self.assertIn(t("weak"),s.identity()[1])


class SingleCheck(unittest.TestCase):
    def test_one_click_three_requests_no_user_text(self):
        from windows.monitor import check_once
        requests = []
        def fake(args, **kwargs):
            requests.append(args)
            self.assertIn("--ephemeral", args)
            self.assertEqual(args[args.index("--sandbox")+1], "read-only")
            self.assertEqual(args[args.index("-m")+1], "gpt-6.3-astra")
            self.assertEqual(kwargs["stdin"], subprocess.DEVNULL)
            Path(args[args.index("-o")+1]).write_text(json.dumps(list(range(1,326))),"utf8")
        def scorer(batch):
            self.assertEqual(set(batch), {"model","samples"})
            self.assertEqual(batch["model"],"gpt-6.3-astra")
            self.assertEqual(len(set(item["count"] for item in batch["samples"])),3)
            for i,item in enumerate(batch["samples"]):
                self.assertIn(item["count"],range(292,333))
                self.assertIn(str(item["count"]),requests[i][-1])
                self.assertEqual(json.loads(item["text"]),list(range(1,326)))
            return {"label":"mixed"}
        args = dict(cli="codex.exe",runner=fake,scorer=scorer)
        self.assertEqual(check_once(("gpt-6.3-astra","high","openai"),**args),{"label":"mixed"})
        for model, provider in [("gpt-6.3-astra","custom"),("unknown","openai")]:
            with self.assertRaises(RuntimeError):
                check_once((model,"high",provider),**args)
        self.assertEqual(len(requests),3)
        self.assertFalse(Path(requests[0][requests[0].index("-o")+1]).exists())

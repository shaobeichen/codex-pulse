import json
import os
from pathlib import Path
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

PLUGIN = Path(__file__).resolve().parents[1] / "plugins" / "codex-pulse"
sys.path.insert(0, str(PLUGIN))
import pulse


class PulseTest(unittest.TestCase):
    def setUp(self):
        env = patch.dict(os.environ, PULSE_LANGUAGE="zh-CN")
        env.start()
        self.addCleanup(env.stop)
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.root = Path(home.name)

    def emit(self, kind, **extra):
        event = dict(session_id="session-secret", turn_id="turn", model="model-a", hook_event_name=kind)
        result = pulse.handle({**event, **extra}, self.root)
        self.assertLessEqual(set(result), {"systemMessage"})
        return result.get("systemMessage", "")

    def test_hook_languages(self):
        for code, expected in (("ja-JP", "要確認"), ("en_US", "Review suggested"), ("fr", "Review suggested")):
            with patch.dict(os.environ, PULSE_LANGUAGE=code):
                self.emit("UserPromptSubmit", prompt=pulse.new_probe())
                msg = self.emit("Stop", last_assistant_message="[]")
                self.assertIn(expected, msg)
                self.assertNotIn("短测", msg)

    def test_changes_are_not_diagnoses(self):
        self.assertIn("开始监测", self.emit("UserPromptSubmit", reasoning_effort="high"))
        self.assertIn("质量未知", self.emit("Stop", last_assistant_message="ok"))
        self.assertEqual("", self.emit("UserPromptSubmit"))
        self.assertIn("high → low", self.emit("Stop", reasoning_effort="low", last_assistant_message="ok"))
        self.assertIn("model-a → model-b", self.emit("UserPromptSubmit", model="model-b"))

    def test_submit_and_verify(self):
        self.emit("UserPromptSubmit", prompt="提取名称，只输出 JSON，不要使用代码块。")
        msg = self.emit("Stop", last_assistant_message="~~~json\n{}\n~~~")
        self.assertIn("无法直接解析", msg)
        self.assertIn("代码围栏", msg)
        self.emit("UserPromptSubmit", prompt="Output JSON only.")
        self.assertIn("明确要求通过", self.emit("Stop", last_assistant_message='{"ok":true}'))

    def test_length(self):
        self.emit("UserPromptSubmit", prompt="介绍一下。回复不超过 3 字。")
        self.assertIn("实际 4", self.emit("Stop", last_assistant_message="一 二\n三四"))

    def test_no_false_rules_from_examples(self):
        for text in ("不要只输出 JSON", "只输出 JSONL", "不用限制在10字", "> 只返回JSON",
                     "~~~\nhello\n~~~", "请解释“只返回 JSON”", "\x60\x60\x60\n只输出 JSON\n\x60\x60\x60"):
            self.assertEqual({}, pulse.rules_for(text), text)
        self.assertEqual({"json": True}, pulse.rules_for("> 只读\n请仅返回JSON。"))

    def test_strict_json(self):
        for bad in ("NaN", "Infinity", "1 2", "{1}", "[] trailing"):
            self.assertTrue(pulse.violations({"json": True}, bad))
        for good in ("{}", "true", "null", "1", '["x"]'):
            self.assertFalse(pulse.violations({"json": True}, good))

    def test_json_type_and_alternatives(self):
        self.assertEqual({}, pulse.rules_for("只输出 JSON 或 YAML"))
        self.assertEqual({}, pulse.rules_for("只输出 JSON Lines"))
        for instruction, answer in (("只输出 JSON 数组", "{}"), ("Return only JSON object", "[]")):
            self.assertTrue(pulse.violations(pulse.rules_for(instruction), answer))

    def test_probe(self):
        self.assertEqual(4, len(pulse.rules_for(pulse.new_probe())["probe"]))
        prompt = pulse.PROBE.format([12, 13, 15, 21, 28, 34, 43, 66])
        self.emit("UserPromptSubmit", prompt=prompt)
        self.assertIn("短测通过", self.emit("Stop", last_assistant_message="[129,63,45,39]"))
        self.emit("UserPromptSubmit", prompt=prompt)
        self.assertIn("正确答案", self.emit("Stop", last_assistant_message="[]"))

    def test_history_bounded_and_separate(self):
        for i in range(6):
            self.emit("UserPromptSubmit", prompt="只返回JSON", turn_id=str(i))
            msg = self.emit("Stop", last_assistant_message="oops", turn_id=str(i))
        self.assertIn("近 5 次明确要求有 5 次未通过", msg)
        self.assertIn("多次偏差", msg)
        self.emit("UserPromptSubmit", prompt=pulse.new_probe())
        self.assertNotIn("多次偏差", self.emit("Stop", last_assistant_message="[]"))

    def test_missing_data(self):
        self.assertIn("模型未知", self.emit("UserPromptSubmit", model=None))
        self.assertIn("无法判断", self.emit("Stop", last_assistant_message=None))
        self.assertEqual("", self.emit("Unknown"))
        self.assertEqual("", self.emit("UserPromptSubmit", agent_id="child"))
        self.assertEqual("", self.emit("UserPromptSubmit", session_id=None))

    def test_no_cross_session_or_turn(self):
        self.emit("UserPromptSubmit", prompt="只返回JSON")
        self.assertIn("质量未知", self.emit("Stop", session_id="other", last_assistant_message="wrong"))
        self.assertIn("质量未知", self.emit("Stop", turn_id="other", last_assistant_message="wrong"))
        self.assertIn("建议复核", self.emit("Stop", last_assistant_message="wrong"))

    def test_compact(self):
        self.emit("UserPromptSubmit", prompt="只输出 JSON")
        self.assertIn("已压缩", self.emit("PostCompact"))
        self.assertIn("建议复核", self.emit("Stop", last_assistant_message="no"))

    def test_attempts(self):
        self.emit("UserPromptSubmit")
        self.assertIn("请求失败", self.emit("PostModelRequest", status="failed", error="private"))
        self.assertEqual("", self.emit("PostModelRequest", status="failed"))
        self.assertIn("模型 model-a → model-b", self.emit("PostModelRequest", model="model-b", status="completed"))
        self.assertIn("2 次请求失败", self.emit("Stop", model="model-b", last_assistant_message="ok"))

    def test_long_turn_metadata_after_submit(self):
        path = self.root / "transcript.jsonl"
        path.write_text("old data\n")
        self.emit("UserPromptSubmit", transcript_path=str(path))
        with path.open("a") as stream:
            stream.write('{"type":"turn_context","payload":{"turn_id":"turn","effort":"medium"}}\n')
            stream.write("x" * (pulse.MAX_TAIL * 2))
        self.assertIn("medium", self.emit("Stop", transcript_path=str(path), last_assistant_message="ok"))

    def test_transcript_tail(self):
        path = self.root / "test.jsonl"
        path.write_text("x" * pulse.MAX_TAIL + '\n{"type":"turn_context","payload":{"turn_id":"turn","effort":"high"}}\n{"type":"turn_context"')
        self.assertIn("high", self.emit("UserPromptSubmit", transcript_path=str(path)))
        self.emit("UserPromptSubmit", turn_id="later", transcript_path=str(path))
        self.assertIn("设置未知", self.emit("Stop", turn_id="later", transcript_path=str(path), last_assistant_message="ok"))

    def test_privacy_and_expiry(self):
        self.emit("UserPromptSubmit", prompt="secret-prompt。只输出JSON")
        self.emit("PostModelRequest", status="failed", error="secret-error")
        self.emit("Stop", last_assistant_message="secret-answer")
        path = self.root / "pulse.sqlite"
        for word in (b"secret-prompt", b"secret-answer", b"secret-error", b"session-secret"):
            self.assertNotIn(word, path.read_bytes())
        db = sqlite3.connect(path)
        self.addCleanup(db.close)
        db.execute("UPDATE sessions SET stamp=1")
        db.commit()
        self.emit("UserPromptSubmit", session_id="new")
        self.assertEqual(1, db.execute("SELECT count(*) FROM sessions").fetchone()[0])

    def test_command_contract(self):
        hooks = json.loads((PLUGIN / "hooks/hooks.json").read_text())["hooks"]
        events = [("UserPromptSubmit", {"prompt": "只输出 JSON"}), ("PostModelRequest", {"status": "completed"}),
                  ("PostCompact", {}), ("Stop", {"last_assistant_message": "oops"})]
        for name, fields in events:
            command = hooks[name][0]["hooks"][0]["command"]
            self.assertEqual(command, 'python3 -I -S "$PLUGIN_ROOT/pulse.py"')
            event = dict(hook_event_name=name, session_id="test", turn_id="t", model="m", **fields)
            # Windows desktop uses the installed Python interpreter without a POSIX shell.
            args = ([sys.executable, "-I", "-S", "-X", "utf8", str(PLUGIN / "pulse.py")]
                    if os.name == "nt" else ["sh", "-c", command])
            result = subprocess.run(args, cwd=self.root, check=True, capture_output=True,
                                    input=json.dumps(event), encoding="utf-8", timeout=3,
                                    env={**os.environ, "PLUGIN_ROOT": str(PLUGIN), "PLUGIN_DATA": str(self.root)})
            self.assertEqual("", result.stderr)
            message = json.loads(result.stdout)
            self.assertLessEqual(set(message), {"systemMessage"})
        self.assertIn("建议复核", message["systemMessage"])


if __name__ == "__main__":
    unittest.main()

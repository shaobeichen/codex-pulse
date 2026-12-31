"""Local monitoring shared by the Windows GUI and the offline replay tests."""
import importlib.util
import json
import math
import os
from datetime import datetime
from pathlib import Path
import re
import shutil
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
PROMPTS = json.loads((ROOT / "shared/prompts.json").read_text("utf8"))
_spec = importlib.util.spec_from_file_location("rules", ROOT / "plugins/codex-pulse/pulse.py")
rules = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(rules)
MAX_LINE = 2 * 1024 * 1024
TAIL = 16 * 1024 * 1024


def numbers(n):
    return PROMPTS["numbers"].replace("{n}", str(n))


def score(samples):
    node = shutil.which("node.exe" if os.name == "nt" else "node")
    if not node:
        raise RuntimeError("请安装 Node.js 22 并重启 Pulse 以启用本地排名。")
    proc = subprocess.run([node, str(ROOT / "windows/score.mjs")], input=json.dumps(samples),
                          text=True, capture_output=True, timeout=20, cwd=ROOT,
                          creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if proc.returncode:
        raise RuntimeError("评分失败，请检查 Node.js 22 和 ModelTrace 数据。")
    return json.loads(proc.stdout)


class Batch:
    def __init__(self):
        self.samples = {}
        self.ranking = []
        self.warning = ""
        self.scope = None
        self.start = 0

    def align(self, scope, now):
        if self.scope != scope or not 0 <= now - self.start < 1800:
            self.__init__()
            self.scope, self.start = scope, now

    def next_size(self):
        return next((n for n in PROMPTS["counts"] if n not in self.samples), PROMPTS["counts"][0])

    def add(self, n, text, scorer=score):
        try:
            values = json.loads(text) if len(text.encode()) < 5000 else None
            if not (isinstance(values, list) and math.ceil(.55*n) <= len(values) <= math.ceil(1.25*n)
                    and all(type(x) is int and 1 <= x <= 355 for x in values)):
                raise ValueError
        except (ValueError, RecursionError):
            self.warning = "数字回复格式或长度不符合要求，请重试。"
            return
        if values in self.samples.values():
            self.warning = "回复重复，未计入。"
            return
        pending = {} if len(self.samples) == 3 else self.samples.copy()
        if n in pending:
            self.warning = "本组已采样，请点下一题。"
            return
        pending[n] = values
        try:
            result = scorer(list(pending.values()))
        except RuntimeError as exc:
            self.warning = str(exc)
            return
        except (OSError, ValueError, subprocess.SubprocessError):
            self.warning = "评分失败，请检查本机 Node.js。"
            return
        self.samples, self.ranking = pending, result["ranking"]
        self.warning = "未达到识别阈值，仅供参考。" if len(pending) == 3 and not result["accepted"] else ""


class Session:
    def __init__(self):
        self.model = self.effort = self.provider = self.turn = ""
        self.child = False
        self.usage = self.limit = self.compactions = 0
        self.batch = Batch()
        self.history = []
        self.last = None
        self.begin("")

    def begin(self, turn):
        if turn and turn == self.turn:
            return
        self.turn, self.done = turn, False
        self.problem = self.notice = ""
        self.commands = self.errors = self.repeats = self.usage = 0
        self.checked = self.compacted = False
        self.last_failed = self.prompt_hash = self.expected = None
        self.rules = {}

    def settings(self, p):
        for name, label in (("model", "模型"), ("effort", "推理设置")):
            new, old = p.get(name), getattr(self, name)
            if isinstance(new, str) and re.fullmatch(r"[\w./:+-]{1,96}", new):
                if old and new != old:
                    self.notice = f"{label}变化  {old} → {new}"
                    self.batch = Batch()
                setattr(self, name, new)

    @property
    def scope(self):
        return self.model, self.effort, self.provider

    def prompt(self, msg):
        if not isinstance(msg, str):
            return
        self.rules = rules.rules_for(msg[-32000:])
        self.prompt_hash = hash(msg.strip())
        self.expected = next((n for n in PROMPTS["counts"] if msg.rstrip().endswith(numbers(n))), None)

    def finish(self, answer, stamp):
        if self.done or not self.turn:
            return
        self.done = True
        if not isinstance(answer, str):
            return
        answer = answer.strip()
        if not answer:
            self.notice = "最终回复为空，请复核。"
        if self.last and len(answer) >= 80 and self.last[0] != self.prompt_hash and self.last[1] == hash(answer):
            self.notice = "不同问题的长回复完全相同。"
        self.last = self.prompt_hash, hash(answer)
        if self.rules and not self.expected:
            self.checked = True
            self.problem = " · ".join(rules.violations(self.rules, answer))
        if self.expected:
            try:
                ts = datetime.fromisoformat(str(stamp).replace("Z", "+00:00")).timestamp()
            except (ValueError, OverflowError, OSError):
                ts = time.time()
            self.batch.align(self.scope, ts)
            self.batch.add(self.expected, answer)
        self.history = (self.history + [bool(self.problem or self.notice)])[-10:]

    def ingest(self, row):
        kind, p = row.get("type"), row.get("payload")
        if self.child or not isinstance(p, dict):
            return
        event, turn = p.get("type"), p.get("turn_id", "")
        if kind == "session_meta":
            src = p.get("source")
            self.child = src == "subagent" or (isinstance(src, dict) and "subagent" in src)
            self.provider = p.get("model_provider", "")
        elif kind == "turn_context":
            if turn:
                self.begin(turn)
            self.settings(p)
        elif kind == "token_usage_record" and (not turn or turn == self.turn):
            self.settings(p)
            self.usage = (p.get("usage") or {}).get("input_tokens", 0)
        elif kind == "response_item" and p.get("role") == "user" and not self.done:
            self.prompt("\n".join(v["text"] for v in p.get("content", []) if isinstance(v.get("text"), str)))
        elif kind == "compacted" or (kind == "event_msg" and event == "context_compacted"):
            if not self.compacted:
                self.compactions += 1
            self.compacted = True
            self.notice = "上下文已压缩，请核对早期要求。"
        elif kind == "event_msg":
            if event == "task_started":
                self.begin(turn)
                self.limit = p.get("model_context_window", 0)
            elif turn and turn != self.turn:
                return
            elif event == "user_message":
                self.prompt(p.get("message"))
            elif event == "token_count":
                info = p.get("info") or {}
                self.limit = info.get("model_context_window") or self.limit
                self.usage = (info.get("last_token_usage") or {}).get("input_tokens") or self.usage
            elif event == "model_rerouted":
                self.notice = "日志记录了模型重路由。"
                self.settings({"model":p.get("to_model")})
            elif event == "item_completed":
                it = p.get("item") or {}
                if it.get("type") == "CommandExecution" and isinstance(it.get("exit_code"), int):
                    self.commands += 1
                    failed = it["exit_code"] != 0
                    self.errors += int(failed)
                    key = hash(str(it.get("command")))
                    self.repeats = self.repeats + 1 if self.last_failed == key else 1
                    self.last_failed = key if failed else None
                    if failed and self.repeats >= 3:
                        self.notice = "同一命令连续失败至少 3 次。"
            elif event in ("turn_aborted", "error"):
                self.notice = "会话已中断或请求失败。"
            elif event == "task_complete":
                self.finish(p.get("last_agent_message"), row.get("timestamp"))

    @property
    def load(self):
        return round(100*self.usage/self.limit) if self.usage and self.limit else 0

    def status(self):
        if self.problem:
            return "#cc3544", self.problem
        if self.notice or (self.expected and self.batch.warning):
            return "#b85c00", self.notice or self.batch.warning
        if self.expected and self.done and self.batch.samples:
            count = len(self.batch.samples)
            if count < 3:
                return "#2062bd", f"数字指纹 · {count}/3"
            if self.batch.ranking[0][0] != self.model:
                return "#b85c00", "会话指纹与模型标识不同，请复测"
            return "#087951", "会话指纹与模型标识相符"
        if self.load >= 80:
            return "#b85c00", "上下文较长，建议新会话对照"
        if self.checked:
            return "#087951", "明确要求通过"
        if self.turn:
            return "#00777e", "未见规则异常" if self.done else "正在观察本轮"
        return "#676b76", "等待本机 Codex 会话"


class Reader:
    def __init__(self):
        self.offset = 0
        self.node = None
        self.session = Session()
        self.discard = False

    def update(self, path):
        stat = path.stat()
        if self.node != stat.st_ino or stat.st_size < self.offset:
            self.__init__()
            self.node = stat.st_ino
        if stat.st_size > self.offset:
            with path.open("rb") as f:
                if not self.offset and stat.st_size > TAIL:
                    self.parse(f.readline(524288))
                    self.offset = stat.st_size - TAIL
                    self.discard = True
                f.seek(self.offset)
                while line := f.readline(MAX_LINE):
                    if len(line) == MAX_LINE and not line.endswith(b"\n"):
                        if not self.discard and re.match(rb'^\{(?:"timestamp":"[^"]+",)?(?:"ordinal":\d+,)?"type":"compacted",',line):
                            self.session.ingest({"type":"compacted","payload":{}})
                        self.discard = True
                    elif not line.endswith(b"\n"):
                        break
                    elif self.discard:
                        self.discard = False
                    else:
                        self.parse(line)
                    self.offset = f.tell()
        self.session.batch.align(self.session.scope, time.time())
        return self.session

    def parse(self, line):
        try:
            self.session.ingest(json.loads(line))
        except (ValueError, AttributeError, TypeError, RecursionError, KeyError):
            pass


class Monitor:
    def __init__(self, root):
        self.root, self.readers = root, {}
        self.next_scan, self.files = 0, []

    def poll(self):
        if time.monotonic() >= self.next_scan:
            self.files = [p for p in self.root.rglob("rollout-*.jsonl") if not p.is_symlink()]
            self.next_scan = time.monotonic()+8
        recent = []
        for p in self.files:
            try:
                stamp = p.stat().st_mtime
                if time.time()-stamp < 604800:
                    recent.append((stamp,p))
            except OSError:
                continue
        candidates = sorted(recent, reverse=True)[:10]
        self.readers = {p:self.readers[p] for _,p in candidates if p in self.readers}
        for _,p in candidates:
            try:
                session = self.readers.setdefault(p, Reader()).update(p)
            except OSError:
                continue
            if session.turn and not session.child:
                return p.stem[-6:], session
        return "", Session()

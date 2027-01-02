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
import sys
import time
import tempfile
import random

BUNDLED = getattr(sys, "frozen", False)
ROOT = Path(sys._MEIPASS) if BUNDLED else Path(__file__).resolve().parents[1]
TRANSLATIONS = json.loads((ROOT / "shared/ui.json").read_text("utf8"))
TEMPLATES = json.loads((ROOT / "shared/prompts.json").read_text("utf8"))


if BUNDLED:
    import pulse as rules
else:
    _spec = importlib.util.spec_from_file_location("rules", ROOT / "plugins/codex-pulse/pulse.py")
    rules = importlib.util.module_from_spec(_spec)
    _spec.loader.exec_module(rules)


def desktop_language():
    # PULSE_LANGUAGE is also used by CI and by portable installations.
    if sys.platform == "win32" and BUNDLED and not os.environ.get("PULSE_LANGUAGE"):
        import winreg
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\shaobeichen\Codex Pulse") as key:
                selected = winreg.QueryValueEx(key, "Language")[0]
            if selected in ("zh", "ja", "en"):
                return selected
        except OSError:
            pass
    return rules.language()


LANG = desktop_language()
PROMPTS = {**TEMPLATES, **TEMPLATES.get(LANG, {})}


def t(key, *args):
    return TRANSLATIONS[key][LANG].format(*args)


MAX_LINE = 2 * 1024 * 1024
TAIL = 16 * 1024 * 1024


def numbers(n, lang=LANG):
    return TEMPLATES.get(lang,TEMPLATES)["numbers"].replace("{n}", str(n))


def score(samples):
    node = str(ROOT / "node.exe") if BUNDLED else shutil.which("node.exe" if os.name == "nt" else "node")
    if not node:
        raise RuntimeError(t("node"))
    proc = subprocess.run([node, str(ROOT / "windows/score.mjs")], input=json.dumps(samples),
                          encoding="utf-8", capture_output=True, timeout=20, cwd=ROOT,
                          creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if proc.returncode:
        raise RuntimeError(t("bank"))
    return json.loads(proc.stdout)


def find_cli():
    # Prefer native executables. Never pass prompts through a shell or cmd wrapper.
    roots = [Path(p) for p in os.get_exec_path() if Path(p).is_absolute()]
    roots += [Path(os.environ.get("LOCALAPPDATA") or Path.home()) / "Programs" / "Codex" / "resources",
              Path.home() / ".local" / "bin"]
    for root in roots:
        if (root / "codex.exe").is_file():
            return root / "codex.exe"
        npm = root / "node_modules" / "@openai" / "codex"
        for vendor in (npm / "vendor", npm / "node_modules" / "@openai" / "codex-win32-x64" / "vendor"):
            exe = vendor / "x86_64-pc-windows-msvc" / "codex" / "codex.exe"
            if exe.is_file():
                return exe
    return None


def check_once(scope, *, cli=None, runner=subprocess.run, scorer=score):
    model, effort, provider = scope
    library = json.loads((ROOT / "vendor/ModelTrace/unified_bank.json").read_text("utf8"))
    if (provider != "openai" or not re.fullmatch(r"gpt-[a-z0-9_.-]+", model)
            or model not in {entry["id"] for entry in library["models"]}):
        raise RuntimeError(t("unknown"))
    cli = cli or find_cli()
    if not cli:
        raise RuntimeError(t("missing"))
    samples = []
    for n in random.SystemRandom().sample(range(292, 333), 3):
        with tempfile.TemporaryDirectory(prefix="pulse-") as work:
            result = Path(work) / "result.txt"
            args = [str(cli), "exec", "--ephemeral", "--skip-git-repo-check", "--ignore-user-config",
                    "--no-read-memories", "--no-subagents", "--sandbox", "read-only", "--web-search",
                    "disabled", "--disable", "plugins", "-m", model, "-o", str(result)]
            if effort in ("none","minimal","low","medium","high","xhigh"):
                args.extend(["--effort",effort])
            runner(args + [numbers(n)], cwd=work, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                   stderr=subprocess.DEVNULL, timeout=180, check=True,
                   creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
            if not result.is_file() or result.stat().st_size > 20000:
                raise RuntimeError(t("retry"))
            samples.append({"count":n, "text":result.read_bytes().decode("utf8")})
    outcome = scorer({"model": model, "samples": samples})
    if "error" in outcome:
        raise RuntimeError(t(outcome["error"]))
    return outcome


class Batch:
    def __init__(self):
        self.samples = {}
        self.ranking = []
        self.warning = ""
        self.accepted = False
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
            self.warning = t("retry")
            return
        if values in self.samples.values():
            self.warning = t("duplicate")
            return
        pending = {} if len(self.samples) == 3 else self.samples.copy()
        if n in pending:
            self.warning = t("duplicate")
            return
        pending[n] = values
        try:
            result = scorer(list(pending.values()))
        except RuntimeError as exc:
            self.warning = str(exc)
            return
        except (OSError, ValueError, subprocess.SubprocessError):
            self.warning = t("node")
            return
        self.samples, self.ranking = pending, result["ranking"]
        self.accepted = bool(result["accepted"])
        self.warning = t("weak") if len(pending) == 3 and not result["accepted"] else ""


class Session:
    def __init__(self):
        self.model = self.effort = self.provider = self.turn = ""
        self.thread = ""
        self.child = False
        self.usage = self.limit = self.compactions = 0
        self.batch = Batch()
        self.history = []
        self.checks = []
        self.last = None
        self.begin("")

    def begin(self, turn):
        if turn and turn == self.turn:
            return
        self.turn, self.done = turn, False
        self.problem = self.notice = ""
        self.answered = False
        self.commands = self.errors = self.repeats = self.usage = 0
        self.checked = self.compacted = False
        self.last_failed = self.prompt_hash = self.expected = None
        self.rules = {}

    def settings(self, p):
        for name in ("model", "effort"):
            new, old = p.get(name), getattr(self, name)
            if isinstance(new, str) and re.fullmatch(r"[\w./:+-]{1,96}", new):
                if old and new != old:
                    self.notice = "changed"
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
        self.expected = next((n for n in PROMPTS["counts"] if any(msg.rstrip().endswith(numbers(n,lang)) for lang in ("zh","en","ja"))), None)

    def finish(self, answer, stamp):
        if self.done or not self.turn:
            return
        self.done = True
        if not isinstance(answer, str):
            return
        answer = answer.strip()
        self.answered = bool(answer)
        if not answer:
            self.notice = "empty"
        if self.last and len(answer) >= 80 and self.last[0] != self.prompt_hash and self.last[1] == hash(answer):
            self.notice = "repeat"
        self.last = self.prompt_hash, hash(answer)
        if answer and self.rules and not self.expected:
            self.checked = True
            self.problem = " · ".join(rules.violations(self.rules, answer))
            self.checks = (self.checks + [bool(self.problem)])[-5:]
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
            self.notice = "compact"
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
                self.notice = "changed"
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
                        self.notice = "command"
            elif event in ("turn_aborted", "error"):
                self.notice = "error"
            elif event == "task_complete":
                self.finish(p.get("last_agent_message"), row.get("timestamp"))

    @property
    def load(self):
        return round(100*self.usage/self.limit) if self.usage and self.limit else 0

    def status(self):
        if self.problem:
            if sum(self.checks) >= 2:
                return "#cc3544", t("risk"), t("repeatFail")
            return "#be8600", t("caution"), t("format" if "JSON" in self.problem else "miss")
        if self.notice in ("repeat", "empty"):
            return "#be8600", t("caution"), t(self.notice)
        if not self.turn or self.notice == "error":
            return "#676b76", t("idle"), t("error" if self.turn else "noSession")
        if not self.answered and not self.history:
            return "#676b76", t("idle" if self.done else "observe"), self.model
        reason = t("normal")
        if self.notice:
            reason = t(self.notice)
        elif self.checked:
            reason = t("passed")
        elif self.load >= 80:
            reason = t("long",self.load)
        return "#087951", t("clear"), reason

    def identity(self):
        b = self.batch
        if not b.ranking:
            return t("fp"), b.warning or t("notTested")
        model, weight = b.ranking[0]
        if len(b.samples) < 3:
            return model, b.warning or t("partial",len(b.samples))
        note = b.warning or t("different" if model != self.model else "top")
        return model, f"{note}  {weight:.1%}"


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
                session.thread = p.stem
                return p.stem[-6:], session
        return "", Session()

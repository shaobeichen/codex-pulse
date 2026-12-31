"""Codex Pulse: advisory hooks only, standard library, Python 3.9+."""
import hashlib
import json
import os
from pathlib import Path
import random
import re
import sqlite3
import sys
import time

EFFORTS = ("none", "minimal", "low", "medium", "high", "xhigh")
PROBE = "Pulse 短测。给定序列 {}，只保留奇数，分别乘以 3 后从大到小排序。只输出 JSON 数组。"
PROBE_PATTERN = re.escape(PROBE).replace(r"\{\}", r"(\[(?:[0-9]{1,2}, ){7}[0-9]{1,2}\])")
MAX_TAIL = 512 * 1024


def new_probe():
    rng = random.SystemRandom()
    numbers = rng.sample(range(11, 100, 2), 4) + rng.sample(range(10, 100, 2), 4)
    rng.shuffle(numbers)
    return PROBE.format(numbers)


def rules_for(prompt):
    """Record constraints, never prompt text. Prefer missing a rule to guessing."""
    rules = {}
    match = re.fullmatch(PROBE_PATTERN, prompt.strip())
    if match:
        numbers = json.loads(match[1])
        rules["probe"] = sorted((3 * n for n in numbers if n % 2), reverse=True)
        return rules
    # Skip examples in fenced blocks, quoted lines and inline code.
    plain = re.sub(r"(`{3}|~~~).*?(?:\1|\Z)|`[^`\n]*`", "", prompt, flags=re.S)
    plain = re.sub(r"^>.*", "", plain, flags=re.M)
    start = r"(?:^|[。！？；，、：,;:\n])\s*"
    request = re.search(
        start + r"(?:(?:请|务必)?(?:只|仅)(?:能|允许)?(?:输出|返回|回复)\s*(?:合法的?|有效的?|纯)?\s*JSON"
        r"|(?:please )?(?:return|output|respond with) only (?:valid )?json"
        r"|(?:please )?(?:return|output) (?:valid )?json only)"
        r"(?![A-Za-z0-9_]|\s*(?:或|or\b|schema\b|lines\b))\s*(数组|对象|array\b|object\b)?",
        plain, re.I,
    )
    if request:
        shape = (request[1] or "").lower()
        rules["json"] = {"数组": "array", "对象": "object"}.get(shape, shape or True)
    japanese = re.search(start + r"JSON *(配列|オブジェクト)? *(?:だけ|のみ)を?(?:出力|返答|返却|返し)(?:して|し|て)?(?:ください)?(?=[。！\s]|$)", plain, re.I)
    if japanese:
        rules["json"] = {"配列": "array", "オブジェクト": "object"}.get(japanese[1], True)
    if re.search(start + r"(?:请)?(?:不要|禁止|不得)(?:使用|包含|输出)?(?:\s*Markdown\s*)?代码块|"
                 + start + r"(?:no code (?:blocks|fences)|do not use code blocks)\b", plain, re.I):
        rules["no_fence"] = True
    limits = re.findall(start + r"(?:请)?(?:全文|回答|回复|输出|总字数)?(?:控制在|不超过|不要超过|最多)\s*"
                        r"([1-9]\d{0,4})\s*(?:个字符|字)(?:以内|之内)?(?=[。，！？；,;.\s]|$)", plain)
    if len(set(limits)) == 1:
        rules["limit"] = int(limits[0])
    return rules


def reject_constant(_):
    raise ValueError("non-JSON constant")


def violations(rules, answer):
    errors = []
    if "probe" in rules or "json" in rules:
        try:
            value = json.loads(answer, parse_constant=reject_constant)
        except (ValueError, RecursionError):
            errors.append("要求纯 JSON，回复无法直接解析")
        else:
            if rules.get("json") == "array" and not isinstance(value, list):
                errors.append("要求 JSON 数组，实际类型不符")
            if rules.get("json") == "object" and not isinstance(value, dict):
                errors.append("要求 JSON 对象，实际类型不符")
            if "probe" in rules and value != rules["probe"]:
                errors.append("短测结果有误，正确答案为 " + json.dumps(rules["probe"]))
    if rules.get("no_fence") and re.search(r"^ {0,3}(?:\x60{3}|~~~)", answer, re.M):
        errors.append("要求不用代码块，检测到代码围栏")
    if "limit" in rules:
        size = sum(not c.isspace() for c in answer)
        if size > rules["limit"]:
            errors.append(f"要求最多 {rules['limit']} 字，实际 {size} 个非空白字符（含标点）")
    return errors


def current_effort(event, pending):
    """The optional transcript is unstable. Never use another turn's metadata."""
    effort = event.get("reasoning_effort")
    if effort in EFFORTS:
        return effort
    name = event.get("transcript_path")
    turn = event.get("turn_id")
    if not name or not turn:
        return None
    try:
        path = Path(name)
        if not path.is_absolute() or path.suffix != ".jsonl" or not path.is_file():
            return None
        with path.open("rb") as stream:
            size = os.fstat(stream.fileno()).st_size
            tail = max(0, size - MAX_TAIL)
            # A long tool result can push metadata out of the tail. Also look
            # around the submit position, where the current turn started.
            if event.get("hook_event_name") == "UserPromptSubmit":
                pending["offset"] = size
            anchor = max(0, pending.get("offset", size) - MAX_TAIL // 2)
            stream.seek(tail)
            lines = stream.read(MAX_TAIL).splitlines()
            if anchor < tail:
                stream.seek(anchor)
                lines = stream.read(MAX_TAIL).splitlines() + lines
        for line in reversed(lines):
            if b'"turn_context"' not in line:
                continue
            try:
                item = json.loads(line)
                data = item.get("payload")
                if item.get("type") == "turn_context" and data.get("turn_id") == turn:
                    return data.get("effort") if data.get("effort") in EFFORTS else None
            except (ValueError, AttributeError, RecursionError):
                continue
    except (OSError, ValueError, TypeError):
        pass
    return None


def configuration(state, event, pending=None):
    model = event.get("model")
    if not isinstance(model, str) or not re.fullmatch(r"[\w./:+-]{1,96}", model):
        model = None
    effort = current_effort(event, pending) if pending is not None else None
    changes = []
    for key, label, value in (("model", "模型", model), ("effort", "推理设置", effort)):
        previous = state.get(key)
        if not value:
            continue
        if previous and previous != value:
            if key == "effort" and EFFORTS.index(previous) > EFFORTS.index(value):
                label += "调低"
            changes.append(f"{label} {previous} → {value}")
        state[key] = value
    return " · ".join([model or "模型未知", effort or "推理设置未知"]), changes


def evaluate(state, event):
    kind = event["hook_event_name"]
    if kind == "PostCompact":
        return "上下文已压缩，建议核对最早提出的要求"
    turn = event.get("turn_id")
    if kind == "PostModelRequest":
        # This event can fire many times per turn. Only inspect the model slug
        # here. Do not parse the transcript or expose provider error messages.
        _, changes = configuration(state, {"model": event.get("model")})
        if event.get("status") == "failed":
            pending = state.get("pending", {})
            if pending.get("turn") == turn:
                pending["failures"] = pending.get("failures", 0) + 1
                if pending["failures"] == 1:
                    changes.append("本轮模型请求失败，可能重试，无法据此判断质量")
        return " · ".join(changes)
    if kind == "UserPromptSubmit":
        rules = rules_for(event.get("prompt") or "")
        state["pending"] = {"turn": turn, "rules": rules}
        label, changes = configuration(state, event, state["pending"])
        if not changes and state.get("started"):
            return None
        state["started"] = True
        return " · ".join(changes) if changes else f"开始监测 · {label}"
    if kind != "Stop":
        return None
    pending = state.get("pending", {})
    if pending and pending.get("turn") != turn:
        return "回复与当前轮次不匹配，质量未知"
    state.pop("pending", None)
    rules = pending.get("rules", {})
    label, changes = configuration(state, event, pending)
    answer = event.get("last_assistant_message")
    parts = []
    if not isinstance(answer, str) or not answer.strip():
        parts.append("未获取到最终回复，无法判断")
    elif rules:
        errors = violations(rules, answer)
        key = "probes" if "probe" in rules else "checks"
        history = state.get(key, [])
        history = (history + [bool(errors)])[-5:]
        state[key] = history
        title = "短测" if key == "probes" else "明确要求"
        if errors:
            parts.append("建议复核")
            parts.extend(errors)
        else:
            parts.append(title + "通过")
        if len(history) > 1:
            parts.append(f"近 {len(history)} 次{title}有 {sum(history)} 次未通过")
        if errors and sum(history) >= 2:
            parts.append("多次偏差，建议新开对话复测")
    else:
        parts.append("无可自动核验的要求，质量未知")
    if pending.get("turn") == turn and pending.get("failures"):
        parts.append(f"本轮有 {pending['failures']} 次请求失败")
    return " · ".join(parts + (changes or [label]))


def handle(event, directory):
    if event.get("agent_id") or event.get("agent_type") or not event.get("session_id"):
        return {}
    if event.get("hook_event_name") not in ("UserPromptSubmit", "Stop", "PostCompact", "PostModelRequest"):
        return {}
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    key = hashlib.sha256(event["session_id"].encode()).hexdigest()
    db = sqlite3.connect(directory / "pulse.sqlite", timeout=0.5)
    try:
        with db:
            db.execute("CREATE TABLE IF NOT EXISTS sessions (key TEXT PRIMARY KEY, stamp INTEGER, data TEXT)")
            now = int(time.time())
            db.execute("DELETE FROM sessions WHERE stamp < ?", (now - 7 * 86400,))
            row = db.execute("SELECT data FROM sessions WHERE key=?", (key,)).fetchone()
            state = json.loads(row[0]) if row else {}
            message = evaluate(state, event)
            db.execute("INSERT OR REPLACE INTO sessions VALUES(?,?,?)", (key, now, json.dumps(state)))
    finally:
        db.close()
    return {"systemMessage": "Pulse · " + message} if message else {}


def main():
    os.umask(0o077)
    if sys.argv[1:] == ["probe"]:
        print(new_probe())
        return
    try:
        root = os.environ.get("PLUGIN_DATA") or os.environ.get("CLAUDE_PLUGIN_DATA")
        if not root or not Path(root).is_absolute():
            raise ValueError("missing plugin data path")
        result = handle(json.load(sys.stdin), Path(root))
    except Exception:
        # A broken monitor must not block Codex or echo potentially sensitive data.
        result = {"systemMessage": "Pulse · 本轮监测不可用，请检查插件数据目录和事件格式"}
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()

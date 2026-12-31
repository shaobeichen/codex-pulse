"""Read-only local MCP view. No transcript access, sockets, or model calls."""
import base64
import runpy
from contextlib import closing
import json
import os
from pathlib import Path
import sqlite3
import sys
import time

ROOT = Path(__file__).resolve().parent
URI = "ui://codex-pulse/report-v1.html"
RESOURCE = dict(uri=URI, name="Codex Pulse", mimeType="text/html;profile=mcp-app")
INFO = dict(name="codex-pulse", version=json.loads((ROOT/"plugin.json").read_text("utf8"))["version"])


def latest():
    directory = os.getenv("PLUGIN_DATA") or os.getenv("CLAUDE_PLUGIN_DATA")
    if not directory or not Path(directory).is_absolute():
        return {"grade":"idle","reason":"unavailable"}
    path = Path(directory)/"pulse.sqlite"
    if path.is_file():
        try:
            with closing(sqlite3.connect(path.as_uri()+"?mode=ro",uri=True,timeout=.25)) as db:
                latest_row = None
                for (data,) in db.execute("SELECT data FROM sessions WHERE stamp >= ?",(time.time()-7*86400,)):
                    row = json.loads(data).get("last")
                    if row and (not latest_row or row["completed"] > latest_row["completed"]):
                        latest_row = row
                if latest_row and time.time()-latest_row["completed"] < 7*86400:
                    return {k:latest_row[k] for k in ("grade","reason","completed","model","effort")}
        except (sqlite3.Error, ValueError, KeyError, TypeError):
            return {"grade":"idle","reason":"unavailable"}
    return {"grade":"idle","reason":"empty"}


def tool(name, view):
    meta = {"ui":{"visibility":["app"]}}
    if view:
        meta = {"ui":{"resourceUri":URI}, "openai/ui":{"entrypoints":[{"type":"thread"}]}}
    return dict(name=name, title="Codex Pulse", description="Show the latest local Codex Pulse check." if view else "Refresh the local check.",
                inputSchema={"type":"object","properties":{},"additionalProperties":False},
                annotations={"readOnlyHint":True,"destructiveHint":False,"openWorldHint":False}, _meta=meta)


def dispatch(method, params):
    if method == "initialize":
        requested = params.get("protocolVersion")
        return dict(protocolVersion=requested if requested in ("2024-11-05","2025-03-26","2025-06-18","2025-11-25") else "2025-11-25",
                    capabilities={"tools":{},"resources":{}},serverInfo=INFO)
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools":[tool("show_pulse",True),tool("refresh_pulse",False)]}
    if method == "tools/call":
        if params.get("name") not in ("show_pulse","refresh_pulse") or params.get("arguments",{}) != {}:
            raise ValueError
        # Keep model id and check details in UI-only metadata.
        result = latest()
        return {"content":[{"type":"text","text":"Codex Pulse · "+result["grade"]}],
                "_meta":{"pulse":result}}
    if method == "resources/list":
        return {"resources":[RESOURCE]}
    if method == "resources/templates/list":
        return {"resourceTemplates":[]}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError
        image = base64.b64encode((ROOT/"assets/pulse.png").read_bytes()).decode("ascii")
        page = (ROOT/"panel.html").read_text("utf8").replace("PULSE_ICON",image)
        prompts = runpy.run_path(str(ROOT/"pulse.py"))["PROBES"]
        page = page.replace("PROBE_LIST",json.dumps([prompts[k] for k in ("zh","en","ja")]))
        return {"contents":[dict(RESOURCE,text=page)]}
    raise LookupError


def serve():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc":"2.0","id":None}
        try:
            msg = json.loads(line)
            if not isinstance(msg,dict) or not isinstance(msg.get("method"),str):
                raise ValueError
            if "id" not in msg:
                continue
            reply["id"] = msg["id"]
            params = msg.get("params",{})
            if not isinstance(params,dict):
                raise ValueError
            reply["result"] = dispatch(msg["method"],params)
        except json.JSONDecodeError:
            reply["error"] = {"code":-32700,"message":"Parse error"}
        except LookupError:
            reply["error"] = {"code":-32601,"message":"Unknown method"}
        except ValueError:
            reply["error"] = {"code":-32602,"message":"Invalid parameters"}
        print(json.dumps(reply),flush=True)


if __name__ == "__main__":
    serve()

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]/"plugins"/"codex-pulse"
sys.path.insert(0,str(ROOT))
import panel
import pulse


class LocalPanel(unittest.TestCase):
    def test_manifest(self):
        portable = json.loads((ROOT/"plugin.json").read_text("utf8"))
        compat = json.loads((ROOT/".codex-plugin/plugin.json").read_text("utf8"))
        self.assertEqual(portable["version"],compat["version"])
        self.assertEqual(portable["extensions"]["com.openai"]["interface"],compat["interface"])
        self.assertTrue((ROOT/compat["interface"]["logo"]).is_file())

    def test_snapshot(self):
        with tempfile.TemporaryDirectory() as directory, patch.dict(os.environ,PLUGIN_DATA=directory):
            self.assertEqual(panel.latest()["reason"],"empty")
            for n,grade in enumerate(["caution","risk","clear"]):
                event = dict(session_id="private-id",turn_id=str(n),model="test-model")
                pulse.handle(dict(event,hook_event_name="UserPromptSubmit",prompt="private-message。只返回JSON"),Path(directory))
                pulse.handle(dict(event,hook_event_name="Stop",last_assistant_message="[]" if n==2 else "private-answer"),Path(directory))
                reply = panel.dispatch("tools/call",{"name":"refresh_pulse"})
                self.assertEqual(reply["_meta"]["pulse"]["grade"],grade)
                self.assertNotIn("private",json.dumps(reply))
                self.assertNotIn("test-model",str(reply["content"]))
            self.assertRaises(ValueError,panel.dispatch,"tools/call",{"name":"show_pulse","arguments":{"path":"/tmp"}})

    def test_handshake(self):
        requests = [("initialize",{"protocolVersion":"2025-11-25"}), ("tools/list",{}),
                    ("resources/read",{"uri":panel.URI}), ("tools/call",{"name":"show_pulse"}),
                    ("resources/read",{"uri":"file:///unknown"})]
        lines = [json.dumps(dict(id=i,jsonrpc="2.0",method=m,params=p)) for i,(m,p) in enumerate(requests)]
        with tempfile.TemporaryDirectory() as temp:
            p = subprocess.run([sys.executable,"-I","-S",str(ROOT/"panel.py")],cwd=temp,check=True,
                               env=dict(os.environ,PLUGIN_DATA=temp),input="\n".join(lines)+"\n",
                               capture_output=True,encoding="utf8",timeout=5)
        init,tools,view,call,error = map(json.loads,p.stdout.splitlines())
        self.assertIn("resources",init["result"]["capabilities"])
        meta = tools["result"]["tools"][0]["_meta"]
        self.assertEqual(meta["openai/ui"]["entrypoints"],[{"type":"thread"}])
        html = view["result"]["contents"][0]["text"]
        self.assertIn("data:image/png;base64,iVBOR",html)
        self.assertIn("<details>",html)
        self.assertNotIn("PROBE_LIST",html)
        self.assertEqual(call["result"]["_meta"]["pulse"]["reason"],"empty")
        self.assertIn("error",error)

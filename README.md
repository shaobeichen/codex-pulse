# Codex Pulse · Codex quality monitor for macOS and Windows

**English** · [简体中文 · Codex 降智检测](README.zh-CN.md) · [日本語 · Codex の回答品質低下をチェック](README.ja.md)

**Is Codex getting dumber, or did it lose track of your instructions?** Codex Pulse is a desktop app for investigating OpenAI Codex quality degradation on macOS and Windows. Hover over the badge beside the model selector to see what changed. Click it to inspect the reasoning setting, context compaction, failed commands and missed instructions.

**Local monitoring uses zero extra model requests.** On Mac, the optional reasoning test uses one request. The ModelTrace fingerprint check uses three. Neither can prove that a previous response came from a downgraded model.

<img src="docs/badge.png" width="405" alt="Codex Pulse flags a reply that failed the requested JSON array check beside the model selector">

<details>
<summary>See a sample report with a matching fingerprint and a reasoning score of 2/4</summary>

<img src="docs/menu.png" width="354" alt="Simulated Codex reasoning test with two missed questions despite a matching model fingerprint">

The two checks measure different things. The fingerprint matched, but the sample missed the arithmetic and constraint questions. Screenshots use simulated data. The app interface and built-in test prompts are in Simplified Chinese.
</details>

## Install on Windows 10 or 11

1. Install [Python 3.10+ with Tk](https://www.python.org/downloads/windows/) and [Node.js 22+](https://nodejs.org/) for local fingerprint scoring.
2. [Download the project ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip), extract the entire folder and double-click [Codex-Pulse-Windows.cmd](Codex-Pulse-Windows.cmd). You can also run `py -3 windows/app.py` from the repository.
3. Open Codex or ChatGPT, then click the floating icon. Drag it if needed. Minimize the panel to keep monitoring. Quit and delete the folder to uninstall.

The Windows preview reads local sessions, checks settings, context, repeated failures and response constraints, and supports both shortcuts. It keeps results in memory. The menu bar, notifications and independent CLI tests described below are Mac features. The Windows app uses the clipboard and Windows UI Automation via PowerShell. If scripts are restricted, paste manually with **Ctrl+V**.

## Quick prompts in the current Codex chat

Click the badge and look for **快捷会话** near the bottom. Pulse never sends a message. You decide when to send it using your normal chat quota.

**No Mac permission needed for copy or drag.** Click a prompt to copy it, then click the chat input and press **⌘V**. You can also drag the button into an editor that accepts dropped text. Copying and automatic paste can replace clipboard contents.

**Optional direct insertion on Mac.** Select **设置自动填入…** and then **打开辅助功能设置** to open System Settings → Privacy & Security → Accessibility. Enable **Codex Pulse** and confirm in macOS. If it is missing, use **在访达中显示** to find the installed app and add it with **+**. The guide updates automatically. If the editor is unavailable, Pulse copies the prompt for manual paste.

[View the setup guide](docs/accessibility.png) · [Apple's Accessibility instructions](https://support.apple.com/guide/mac-help/mh43185/mac)

- **鹈鹕生图** inserts the exact [pelican SVG animation prompt](shared/prompts.json) below. Check the order of the riders and the animation yourself. There is no automatic visual grade.
- **数字指纹** inserts one numeric challenge into the current chat. Wait for the final answer before clicking again. After one or two valid replies, Pulse shows three ranked candidates. After three, it adds their relative weights within the reference library. The top candidate can still fall short of the acceptance threshold.

> 创建一个HTML，内容是SVG绘制一个鹈鹕骑骑士骑菠萝骑外星人骑北极熊骑东北虎骑小米su7骑自行车的2D动画，你不需要任何测试

<img src="docs/shortcuts.png" width="354" alt="Quick prompts and three ranked ModelTrace candidates in the Mac panel using simulated data">

Inspired by [Dubias](https://lm.ikale.io/) and its [sampling method](https://github.com/Ikaleio/dubias), Pulse asks for 307, 319 and 331 integers from 1 to 355. It scores locally using the bundled **23-model ModelTrace library**. Rankings can differ from Dubias. Pulse does not submit chats or keys to that site. Exact duplicate arrays are rejected. Samples are grouped by session, provider, model and effort for up to 30 minutes. Prior replies in the same chat can bias later samples. A relative weight is not the probability that a hidden model switch occurred.

## Install on macOS

You need macOS 13 or later, local Codex session logs and Apple Command Line Tools. Run `xcode-select --install` if needed and wait for it to finish. The app interface is in Simplified Chinese.

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
./install-mac.command
```

The installer builds and signs the app locally, installs it in `~/Applications/Codex Pulse.app` and launches it. It stops if a copy already exists. The app is not notarized by Apple. Installation requires no administrator privileges, Python, Node.js or separate API key.

Open a Codex chat in the desktop app. Drag the badge next to the model name if needed. Pulse remembers the position. Click **重置位置** to reset it or **输入框旁显示图标** to hide it. The menu bar opens the same report. The bell enables alerts and pause stops log reading until you resume.

The Mac app runs independently. For text alerts on macOS or Linux, see the optional [Codex Hooks plugin](docs/plugin.md) (Chinese, Python 3.9+). Disable the plugin if you only want the badge. Ordinary ChatGPT web chats are outside the monitor's scope.

## How to check for a Codex model downgrade

1. **Check the session first.** Match the last six characters of the session ID in the panel. Pulse follows the most recently written local main session. A parallel CLI task can take precedence over the chat on screen.
2. **Compare the model and reasoning effort.** Check for a recorded switch or context compaction. If a long chat starts missing requirements, repeat the same self-contained prompt in a new chat with the same settings.
3. **Compare the answers against a known result.** Try the prompt below in both chats. Each message you send uses normal Codex quota. The Mac badge checks the JSON format. Compare the numbers yourself, or use the automatically graded Quick Check for fresh questions.

> Return only JSON. From [12, 13, 15, 21, 28, 34, 43, 66], keep the odd numbers, multiply each by 3 and return the results as an array in descending order.

Expected output is `[129,63,45,39]`. A valid array with the wrong values can pass a format check. A single mistake does not establish a model downgrade.

## What the Mac badge means

| Indicator | What to check |
| --- | --- |
| Teal waveform | No current rule fired. The answer can still contain mistakes. |
| Green check | An explicit requirement passed or an independent test succeeded. Check the label and time. |
| Orange triangle | Review a settings change, long context, compaction, execution issue, fingerprint mismatch or one missed question. |
| Red exclamation | Review a specific response discrepancy or at least two missed questions. A passing probe cannot override a flagged response. |
| Blue or gray | Blue indicates observation or an inconclusive test. Gray means waiting or paused. |

### Optional Mac tests and quota

| Button | Requests | How it works |
| --- | ---: | --- |
| **能力快测** · Quick Check | 1 | Four randomized tasks covering filtering, arithmetic, ordering and constraints. Pulse computes the answers locally. A malformed response is unscored. |
| **模型指纹** · Model fingerprint | 3 | ModelTrace compares three numeric samples against its local reference library. An inconclusive result is left unattributed. Only listed models are supported. |

Click a button and confirm to start. Both tests require a compatible, signed-in Codex CLI and an OpenAI GPT model. Pulse looks in the ChatGPT and Codex app bundles and common Homebrew locations. It uses `codex exec --ephemeral` with a temporary read-only workspace and the default login, ignoring user configuration. It does not copy the original chat or project into the prompt. CLI policies and network behavior still apply. Stopping a test cannot recover quota already used.

The latest result of each type applies for **30 minutes** to the same session, provider, model and reasoning effort. To start a Quick Check from Terminal, replace `abc123` with the session suffix. A match immediately uses one request. A mismatch cancels the test.

```sh
"$HOME/Applications/Codex Pulse.app/Contents/MacOS/CodexPulse" --quick-check --confirm-one-request abc123
```

## Frequently asked questions

### Can Codex Pulse detect silent model switching?

Pulse can show model IDs, reasoning effort and rerouting events **recorded in local logs**. Manual switches can trigger alerts too. Pulse has no direct view of server routing or compute allocation. A fingerprint describes new requests, which may take a different route. Four correct answers cannot establish overall coding ability. False-positive rates have not been independently measured.

### Why does Codex forget instructions in long chats?

Context compaction is one clue. Pulse estimates usage from the latest request's input tokens divided by the context window. Around 80% it can suggest a fresh chat. This is a heuristic. A low reasoning token count alone never triggers a downgrade warning.

### What can the local rules check?

The last ten completed turns show alerts, including empty replies and identical long replies to different prompts. Pulse also flags three consecutive failures of the same command and some claims that tests passed after a failed test command. Exit codes alone cannot establish correctness.

Pulse tracks up to ten final replies with recognized requirements separately. Rules cover common English and Chinese JSON and code fence instructions, plus Chinese length limits counting non-whitespace characters including punctuation. Quotes and multi-turn conditions may be misread. See [log parsing and rules](mac/Monitor.swift), [scoring and priorities](mac/Assessment.swift) and [test cases](tests/MacTests.swift).

### Why is the badge missing or in the wrong place?

The badge is a separate window. It follows the foreground desktop app and hides when you switch apps. Position estimation uses window geometry without screen recording. If Accessibility access is already enabled, Pulse tries to locate the model control. Layout changes can shift the badge.

Pulse checks known files about every two seconds and scans for new ones every eight seconds under `$CODEX_HOME/sessions` (default `~/.codex/sessions`). It looks for a main session among the ten most recent rollout files modified in the past seven days. Initial reads of large files use header metadata and the last 16 MiB. Missing logs, oversized lines, format changes and incomplete turns can cause gaps.

## Mac privacy, updates and removal

Passive monitoring parses local chats and commands in memory without uploading them or creating a chat database. Notifications may display the model and alert reason. Local preferences store badge settings and up to 12 test summaries, including session filename, settings, time and missed question indices or fingerprint candidate. Expired summaries are pruned on load or save. [Independent tests](mac/Probe.swift) use the network via Codex CLI and remove temporary output on normal exit. The optional plugin has separate storage.

To update, quit Pulse, move the old app aside and run `git pull --ff-only && ./install-mac.command` in the repository. To uninstall, quit and remove the app. It installs no login item or background service.

## Build and verify on Mac

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

The build verifies the local signature and scores synthetic samples. Tests cover log rotation, model changes, response rules, simulated CLI probes and the Python plugin. They use no paid model calls. The Python tests require Python 3.9+.

Codex Pulse is an independent project. The fingerprint library and scorer come from [xqy2006/ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard). See the [upstream MIT license](vendor/ModelTrace/LICENSE) and [library provenance](vendor/ModelTrace/provenance.json).

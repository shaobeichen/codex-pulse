<h1 align="center"><img src="plugins/codex-pulse/assets/pulse.png" width="34" alt=""> Codex Pulse</h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="mac/Info.plist"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.1-3268d4"></a>
  <a href="install-mac.command"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="Codex-Pulse-Windows.cmd"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Is Codex getting dumber?** Hover over the badge by the model picker to see why an answer was flagged. Click for the quality check and closest model fingerprint. Routine monitoring runs locally with **zero extra model requests**.

| Installation | How it works |
| --- | --- |
| [Install directly](#direct) | [Download the source ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip) to build on Mac or extract and run on Windows |
| [Install through Codex](#installer) | Add the project marketplace, select **Codex Pulse Installer** and ask Codex to install the same desktop badge |

<p align="center"><img src="docs/pulse-en.png" width="354" alt="Simulated Codex quality check showing 2/4 correct and a top model fingerprint weight of 91.5%"></p>

Simulated result. 🟢 No signs of decline · 🟡 Review suggested · 🔴 Likely quality drop.

<a id="direct"></a>

## Option 1 · Install directly

### macOS 13+

Install Apple Command Line Tools with `xcode-select --install` if needed.

If you already downloaded the ZIP, open Terminal in the extracted folder and run `sh install-mac.command`. Otherwise use Git.

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
./install-mac.command
```

This builds, locally signs and launches `~/Applications/Codex Pulse.app`. No admin access, Node.js or separate API key required. The app is not Apple-notarized. Open the same panel from the menu bar. Use **More options** to pause, manage notifications, adjust the badge or run a separate fingerprint test.

### Windows 10 / 11 preview

1. Install [Python 3.10+ with Tk](https://www.python.org/downloads/windows/). Fingerprint scoring also needs [Node.js 22+](https://nodejs.org/).
2. [Download the ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip), extract the entire folder and double-click [Codex-Pulse-Windows.cmd](Codex-Pulse-Windows.cmd). Alternatively, run `py -3 windows/app.py` from the repository.
3. Open Codex and click the badge next to the model picker. Monitoring continues when minimized. Windows supports local checks and both prompt shortcuts. Separate CLI tests are Mac-only.

<a id="installer"></a>

## Option 2 · Install through Codex

1. Open **Plugins → Add → Add marketplace** in Codex desktop. Paste `https://github.com/shaobeichen/codex-pulse.git`. Refresh the marketplace if you already added Pulse.
2. Find and install **Codex Pulse Installer**. In a new chat, select its **Install Codex Pulse** skill and ask “Install the Codex Pulse desktop badge on this computer.”
3. Approve the download and installation when prompted. The installer verifies the source and launches the app. Open a local Codex chat and drag the badge into place if needed.

**Installing the plugin adds a skill. Run it once to install the app.** The same platform requirements apply. The Mac skill uses Python 3 from Apple Command Line Tools. Windows installs to `%LOCALAPPDATA%\Programs\Codex Pulse`. You can disable Installer afterwards. No monitoring hooks are required.

<details>
<summary>Add the installer from Codex CLI</summary>

```sh
codex plugin marketplace add https://github.com/shaobeichen/codex-pulse.git
codex plugin add codex-pulse-installer@pulse-local
```

For an existing marketplace, replace the first line with `codex plugin marketplace upgrade pulse-local`. Then invoke `$codex-pulse-installer:install-codex-pulse` in a new chat.

</details>

You need a Codex client that writes local session logs. On launch the panel and shortcuts follow your system language. Pulse supports English, Simplified Chinese and Japanese, with English as the fallback. Restart Pulse after changing languages.

<p align="center">⭐ A star would make our day &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star on GitHub</a></p>

## ✨ What does Codex Pulse check?

| Badge | What triggered it | What to try |
| --- | --- | --- |
| 🟢 No signs of decline | No local quality flags, or 4/4 on the quick check | Continue working and verify important answers |
| 🟡 Possible quality drop | One missed requirement, an empty reply, an identical long reply to a different question, or one wrong test answer | Ask again with just the missed constraint |
| 🔴 Likely quality drop | A missed requirement this turn and at least two misses in the last five checkable replies, or two or more wrong test answers | Compare a similar task in a fresh chat with the same settings |
| ⚪ Waiting or paused | No usable reply yet, an interrupted request or paused monitoring | Check the session and local logs |

Codex Pulse checks local session logs for signs of model degradation. Long chats, context compaction, a model change or a different fingerprint alone won't turn the badge red. Green means the checks found no issue. Pulse cannot verify every answer or see hidden routing or compute allocation.

**Why is the badge red with a 91.5% match?** In this simulated example, the number samples look like the selected model, but it missed two out of four reasoning questions. A close fingerprint match can coexist with poor answers.

## ⚡ Three shortcuts

- **Quick check** (Mac) asks four randomized reasoning questions in **one separate request** after confirmation. Pulse grades the answers locally and flags invalid output as unscored.
- **Pelican SVG** prepares a [layered animation prompt](shared/prompts.json). Inspect the result yourself. Did each rider end up in the right place?
- **Numbers** prepares a fingerprint question in your current chat. Send it, wait for the final reply and repeat twice. The first two samples show a tentative leader and progress. After three valid replies you see just the top model and its relative weight.

> Create an HTML file with a 2D SVG animation of a pelican riding a knight riding a pineapple riding an alien riding a polar bear riding a Siberian tiger riding a Xiaomi SU7 riding a bicycle. No tests are needed.

**Neither prompt sends automatically.** On Mac, click to copy and paste with **⌘V**, or drag into a compatible composer. For direct insertion, choose [Set up autofill](docs/guide-en.png) and enable Codex Pulse in System Settings → Privacy & Security → Accessibility. On Windows use **Ctrl+V** if automatic insertion is unavailable. Insertion can overwrite the clipboard. Sending the draft uses normal chat quota.

## 💬 FAQ

**Does 91.5% mean a 91.5% chance of a model swap?** The percentage is the leading model’s relative weight among 23 candidates in the local ModelTrace library. The actual model may be outside the library. “Inconclusive” means the identification threshold was missed, even with a high weight. Sampling follows [Dubias](https://lm.ikale.io/). Local scoring can differ from the website.

**Why does the badge refer to another chat?** Pulse follows the most recently written local main session. When the CLI is active in parallel, check the last six characters of the session ID under **More options**. Ordinary ChatGPT web chats are outside its scope. Drag the badge if the estimated position is off.

**How can I try a local check?** Ask “Return only JSON. List three fruits in an array.” Extra prose will trigger a format warning. Correct formatting alone cannot verify the answer.

<details>
<summary>How checks work, privacy and quota</summary>

- Pulse reads local logs under `$CODEX_HOME/sessions` (default `~/.codex/sessions`) in memory. Logs may contain chat and commands. Missing, truncated or changed logs and parallel tasks can cause missed or inaccurate alerts. No chats or keys are sent to Dubias.
- The three prompts ask for 307, 319 and 331 integers from 1 to 355. Pulse combines distinct samples within 30 minutes for the same session, model, provider and effort. Earlier replies may influence later ones.
- Optional Mac tests use the signed-in Codex CLI with supported OpenAI GPT models. Confirming a quick check consumes one request, a separate fingerprint test three. Pulse uses a temporary read-only workspace, ignores user config and excludes the original chat and project. Custom routing may differ. A new test cannot identify the model behind a past reply.
- Windows keeps results in memory. Mac retains badge and notification preferences plus up to 12 summaries containing session identifiers, settings, time and missed question indices or fingerprint results. Only results from the last 30 minutes for matching settings and session apply.

</details>

## 🛠 Updates and development

To update, quit the app, move the old app or folder aside and use either method above. On Mac you can quit `CodexPulse` in Activity Monitor. Remove the app or folder to uninstall. The older [chat alerts plugin](docs/plugin.md) is independent of the installer. Disable it to avoid duplicate alerts.

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

Tests use synthetic samples. Run `python3 -m unittest discover -s tests -v` for Python tests alone. Full scoring tests require Node.js 22+. See [grading logic](mac/Assessment.swift) and the [Windows monitor](windows/monitor.py).

## 🤝 Credits

[ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) supplies the local fingerprint library and scorer, with the [original license](vendor/ModelTrace/LICENSE) and [provenance](vendor/ModelTrace/provenance.json). [Dubias](https://github.com/Ikaleio/dubias) inspired the sampling workflow. Codex Pulse is an independent project.

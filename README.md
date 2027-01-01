<h1 align="center"><img src="plugins/codex-pulse/assets/pulse.png" width="34" alt=""> Codex Pulse</h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="https://github.com/shaobeichen/codex-pulse/releases/latest"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.2-3268d4"></a>
  <a href="#download"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="#download"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Is Codex getting dumber?** Codex Pulse adds a quality indicator next to the model picker. Hover to see which instruction Codex missed, or click for details. Run an optional fingerprint check to see which model the output resembles. Routine checks stay on your computer and **use no extra model requests**.

## Preview

<p align="center"><img src="docs/pulse-en.png" width="354" alt="Simulated Codex quality check showing 2/4 correct and a top model fingerprint weight of 91.5%"></p>

Simulated result. 🟢 No signs of decline · 🟡 Review suggested · 🔴 Likely quality drop.

<a id="download"></a>

## Get Codex Pulse

Choose one option. The direct download needs no terminal or developer tools.

| [**Download for Mac · DMG**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | [**Download for Windows · EXE**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | [**Install with Codex**](#installer) |
| :---: | :---: | :---: |
| macOS 13+ · Apple Silicon / Intel | Windows 10 / 11 · x64 · preview | Copy marketplace link ↓ |

<a id="installer"></a>

**Copy marketplace link**

```text
https://github.com/shaobeichen/codex-pulse.git
```

The Mac app is not notarized and the Windows installer is unsigned. Your system may warn you on first launch. Only proceed if you trust the source. [Apple’s guide to opening apps](https://support.apple.com/en-us/102445)

## Installation

**Mac**　Open the DMG and drag **Codex Pulse** to the **Applications** folder beside it. Open Codex Pulse from Applications.

**Windows**　Double-click **Codex-Pulse-Setup.exe** and follow the installer. You can reopen Codex Pulse from the Start menu.

**Through Codex**

1. In the Codex desktop app, go to **Plugins → Add → Add marketplace** and paste the link above. If you already added Pulse, refresh the marketplace.
2. Find **Codex Pulse Installer** and click **Install**.
3. In a new chat, choose the **Install Codex Pulse** skill and send “Install Codex Pulse on this computer.” Confirm the download and installation when prompted.

Pasting the link adds the marketplace. Running the skill once installs the same desktop app as the direct download. You can then disable the installer.

**How do I know it worked?** Open a local Codex chat. Look for a pulse icon just left of the model name at the bottom right of the composer. Drag it to adjust its position. Monitoring works without Accessibility access.

## More about Codex Pulse

You need a Codex client that writes local session logs. On launch the panel and shortcuts follow your system language. Pulse supports English, Simplified Chinese and Japanese, with English as the fallback. Restart Pulse after changing languages.

<p align="center">⭐ A star would make our day &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star on GitHub</a></p>

### ✨ What does Codex Pulse check?

| Badge | What triggered it | What to try |
| --- | --- | --- |
| 🟢 No signs of decline | No local quality flags, or 4/4 on the quick check | Continue working and verify important answers |
| 🟡 Possible quality drop | One missed requirement, an empty reply, an identical long reply to a different question, or one wrong test answer | Ask again with just the missed constraint |
| 🔴 Likely quality drop | A missed requirement this turn and at least two misses in the last five checkable replies, or two or more wrong test answers | Compare a similar task in a fresh chat with the same settings |
| ⚪ Waiting or paused | No usable reply yet, an interrupted request or paused monitoring | Check the session and local logs |

Codex Pulse checks local session logs for signs of model degradation. Long chats, context compaction, a model change or a different fingerprint alone won't turn the badge red. Green means the checks found no issue. Pulse cannot verify every answer or see hidden routing or compute allocation.

**Why is the badge red with a 91.5% match?** In this simulated example, the number samples look like the selected model, but it missed two out of four reasoning questions. A close fingerprint match can coexist with poor answers.

### ⚡ Three shortcuts

- **Quick check** (Mac) asks four randomized reasoning questions in **one separate request** after confirmation. Pulse grades the answers locally and flags invalid output as unscored.
- **Pelican SVG** prepares a [layered animation prompt](shared/prompts.json). Inspect the result yourself. Did each rider end up in the right place?
- **Numbers** prepares a fingerprint question in your current chat. Send it, wait for the final reply and repeat twice. The first two samples show a tentative leader and progress. After three valid replies you see just the top model and its relative weight.

> Create an HTML file with a 2D SVG animation of a pelican riding a knight riding a pineapple riding an alien riding a polar bear riding a Siberian tiger riding a Xiaomi SU7 riding a bicycle. No tests are needed.

**Neither prompt sends automatically.** On Mac, click to copy and paste with **⌘V**, or drag into a compatible composer. For direct insertion, choose [Set up autofill](docs/guide-en.png) and enable Codex Pulse in System Settings → Privacy & Security → Accessibility. On Windows use **Ctrl+V** if automatic insertion is unavailable. Insertion can overwrite the clipboard. Sending the draft uses normal chat quota.

### 💬 FAQ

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

### 🛠 Updates and development

Quit Pulse before updating. Replace the existing Mac app in its original location or rerun Setup on Windows. On Mac you can quit `CodexPulse` in Activity Monitor and move the app to Trash to uninstall. On Windows uninstall from Settings → Apps. Disable the older [chat alerts plugin](docs/plugin.md) to avoid duplicate alerts.

<details>
<summary>Build and test from source</summary>

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

Tests use synthetic samples. Run `python3 -m unittest discover -s tests -v` for Python tests alone. Full scoring tests require Node.js 22+. See [grading logic](mac/Assessment.swift) and the [Windows monitor](windows/monitor.py).

</details>

### 🤝 Credits

[ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) supplies the local fingerprint library and scorer, with the [original license](vendor/ModelTrace/LICENSE) and [provenance](vendor/ModelTrace/provenance.json). [Dubias](https://github.com/Ikaleio/dubias) inspired the sampling workflow. Codex Pulse is an independent project.

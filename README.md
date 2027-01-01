<p align="center">
  <img src="docs/banner.svg" alt="Codex Pulse" width="100%">
</p>

<h1 align="center"><img src="docs/wordmark.svg" alt="Codex Pulse" width="242" height="40"></h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="https://github.com/shaobeichen/codex-pulse/releases/latest"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.5-3268d4"></a>
  <a href="LICENSE"><img alt="GPL-2.0-only" src="https://img.shields.io/badge/license-GPL--2.0--only-217a65"></a>
  <a href="#download"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="#download"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Is Codex getting dumber?** Codex Pulse adds a quality indicator next to the model picker. Hover to see which instruction Codex missed, or click for details. Run an optional fingerprint check to see which model the output resembles. Routine checks stay on your computer and **use no extra model requests**.

<p align="center">⭐ A star would make our day &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star on GitHub</a></p>

## Preview

<p align="center"><img src="docs/pulse-en.png" width="354" alt="Simulated Codex quality check showing 2/4 correct and a top model fingerprint weight of 91.5%"></p>

Simulated result. 🟢 No signs of decline · 🟡 Review suggested · 🔴 Likely quality drop.

<a id="download"></a>

## Get Codex Pulse

**We recommend installing through Codex.** Copy this link into **Add marketplace** in the desktop app. It works on both Mac and Windows.

```text
https://github.com/shaobeichen/codex-pulse.git
```

[Follow the illustrated steps](#installer) · [Download for Mac or Windows](#standalone)

<a id="installer"></a>

## Install through Codex (recommended)

### 1–2　Add the Pulse marketplace

1. In the ChatGPT desktop app, open Codex and choose **Plugins** in the sidebar. Select **Add → Add marketplace** at the top right.
2. Paste the link above and confirm. If you already added **Pulse**, refresh the marketplace.

![Illustration of Add marketplace and the Codex Pulse repository URL](docs/marketplace-en.svg)

### 3–4　Install and run the installer

3. Choose the **Pulse** marketplace, search for **Codex Pulse Installer** and select **Install**. Look for **Installer** in the name. The older Codex Pulse plugin provides text alerts.
4. Open a **new chat**, type [`@`](https://learn.chatgpt.com/docs/plugins) in the composer, select **Install Codex Pulse** and send “Install Codex Pulse on this computer.” Approve the download and installation when prompted. On Windows, follow the Setup wizard to finish.

![Illustration of Codex Pulse Installer and the Install Codex Pulse skill in a new chat](docs/installer-en.svg)

**Look for the badge** beside the model name at the bottom right of a local Codex chat. On Mac, a white icon also appears in the menu bar. Drag the badge to adjust its position. Monitoring works without Accessibility access.

> Adding the marketplace and installing the plugin makes the skill available. Run it once to install the desktop app. The app runs independently, so you can then disable the installer. If the skill is missing, refresh Plugins and open a new chat.

<a id="standalone"></a>

## Install directly

If you don’t see **Add marketplace**, download the same desktop app below. Choose one installation method. No developer tools are needed.

| Platform | Download | Installation |
| --- | --- | --- |
| macOS 13+ · Apple silicon / Intel | [**Download DMG**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | Open the DMG, drag **Codex Pulse** into **Applications** and open it from there. |
| Windows 10 / 11 · x64 preview | [**Download EXE**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | Double-click **Codex-Pulse-Setup.exe** and follow Setup. Reopen the app from the Start menu. |

#### Mac only · If Apple cannot verify the app

The Mac app is not notarized. The DMG includes [first-launch instructions](mac/First-Open.txt).

1. Open **Codex Pulse** from Applications. Dismiss the verification alert.
2. Only if you trust the download from the [project release](https://github.com/shaobeichen/codex-pulse/releases), go to **Apple menu → System Settings → Privacy & Security** and scroll to **Security**.
3. Next to **Codex Pulse**, click **Open Anyway** and confirm. If the option is missing, try opening the app again.

Keep global security settings intact. Stop if macOS reports malware or damage. [Apple’s guide](https://support.apple.com/en-us/102445)

The Windows installer is unsigned and may trigger a system warning.

## More about Codex Pulse

Both platforms need local Codex session logs. Pulse follows your system language by default and supports English, Simplified Chinese and Japanese. Other languages fall back to English.

### Mac menu bar

Click the white icon to see results. Right-click to toggle **Open at Login** (on by default), open [Settings](docs/settings-en.png), or **Quit Codex Pulse** for this session.

Switching languages updates the panel and guide immediately. You can also manage notifications, show or hide the badge, and reset its position. Only automatic positioning needs [Accessibility access](docs/guide-en.png). Pulse detects permission changes and restarts itself if needed. You can always drag the badge manually.

### ✨ What does Codex Pulse check?

| Badge | What triggered it | What to try |
| --- | --- | --- |
| 🟢 No signs of decline | No local quality flags, or 4/4 on the quick check | Continue working and verify important answers |
| 🟡 Possible quality drop | One missed requirement, an empty reply, an identical long reply to a different question, or one wrong test answer | Ask again with just the missed constraint |
| 🔴 Likely quality drop | A missed requirement this turn and at least two misses in the last five checkable replies, or two or more wrong test answers | Compare a similar task in a fresh chat with the same settings |
| ⚪ Waiting or paused | No usable reply yet, an interrupted request or paused monitoring | Check the session and local logs |

Codex Pulse checks local session logs for signs of model degradation. Long chats, context compaction, a model change or a different fingerprint alone won't turn the badge red. Green means the checks found no issue. Pulse cannot verify every answer or see hidden routing or compute allocation.

**Why is the badge red with a 91.5% match?** In this simulated example, the number samples look like the selected model, but it missed two out of four reasoning questions. A close fingerprint match can coexist with poor answers.

### ⚡ Check now

Select **Check now · 1 request** below Fingerprint to send one standalone sampling prompt through the signed-in Codex CLI. This uses one request, excludes the current chat and never retries automatically. Pulse shows the closest model in the local library and its relative weight. Treat a single sample as preliminary.

On Mac, [More options](docs/options-en.png) includes a four-question **Quick check** (one request) and a three-request **Fingerprint** test. Each asks for confirmation. Routine monitoring makes no model requests.

### 💬 FAQ

**Does 91.5% mean a 91.5% chance of a model swap?** The percentage is the leading model’s relative weight among 23 candidates in the local ModelTrace library. The actual model may be outside the library. “Inconclusive” means the identification threshold was missed, even with a high weight. Sampling follows [Dubias](https://lm.ikale.io/). Local scoring can differ from the website.

**Why does the badge refer to another chat?** Pulse follows the most recently written local main session. When the CLI is active in parallel, check the last six characters of the session ID under **More options**. Ordinary ChatGPT web chats are outside its scope. Drag the badge if the estimated position is off.

**How can I try a local check?** Ask “Return only JSON. List three fruits in an array.” Extra prose will trigger a format warning. Correct formatting alone cannot verify the answer.

<details>
<summary>How checks work, privacy and quota</summary>

- Pulse reads local logs under `$CODEX_HOME/sessions` (default `~/.codex/sessions`) in memory. Logs may contain chat and commands. Missing, truncated or changed logs and parallel tasks can cause missed or inaccurate alerts. No chats or keys are sent to Dubias.
- Active checks need a signed-in Codex CLI (codex.exe on Windows). The one-request check supports OpenAI GPT models in the library. It uses a temporary read-only workspace and ignores user configuration. Custom routes may differ. A separate test cannot identify the model behind a past reply.
- Windows keeps results in memory. Mac retains badge and notification preferences plus up to 12 summaries containing session identifiers, settings, time and missed question indices or fingerprint results. Only results from the last 30 minutes for matching settings and session apply.

</details>

### 🛠 Updates and development

Quit Pulse before updating. Replace the existing Mac app in its original location or rerun Setup on Windows. On Mac you can quit Pulse from the menu bar and move the app to Trash to uninstall. On Windows uninstall from Settings → Apps. Disable the older [chat alerts plugin](docs/plugin.md) to avoid duplicate alerts.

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

### License

Original Codex Pulse code is licensed under [GNU GPL v2.0 only](LICENSE). Third-party components retain their respective licenses as described in [NOTICE](NOTICE). [Download the corresponding source and build scripts](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip).

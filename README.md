<p align="center">
  <img src="docs/banner.svg" alt="Codex Pulse" width="100%">
</p>

<h1 align="center"><img src="docs/wordmark.svg" alt="Codex Pulse" width="242" height="40"></h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="https://github.com/shaobeichen/codex-pulse/releases/latest"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.6-3268d4"></a>
  <a href="LICENSE"><img alt="GPL-2.0-only" src="https://img.shields.io/badge/license-GPL--2.0--only-217a65"></a>
  <a href="#download"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="#download"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Is Codex getting dumber?** Codex Pulse checks for missed instructions in local Codex replies. Hover over the badge beside the model name to see what went wrong, or click for details. Routine monitoring uses no extra requests. Choose **Check now** to compare model fingerprints.

<p align="center">⭐ A star would make our day &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star on GitHub</a></p>

## Preview

<p align="center"><img src="docs/pulse-en.png" width="354" alt="Codex Pulse example showing two correct answers out of four and a consistent model fingerprint"></p>

🟢 No issue flagged　🟡 Review suggested　🔴 Quality warning　·　[Expanded panel](docs/options-en.png)

In this simulation the model got two of four questions right, so the badge is red. Its fingerprint still matches. A number sequence can resemble a model’s output even when the model gets an answer wrong.

<a id="download"></a>

## Get Codex Pulse

**We recommend installing through Codex.** Copy this link into **Add marketplace** in the desktop app. It works on both Mac and Windows.

```text
https://github.com/shaobeichen/codex-pulse.git
```

[Follow the illustrated steps](#installer) · [Download for Mac or Windows](#standalone)

<a id="installer"></a>

### Install through Codex

#### 1–2　Add the Pulse marketplace

1. In the ChatGPT desktop app, open Codex and choose **Plugins** in the sidebar. Select **Add → Add marketplace** at the top right.
2. Paste the link above and confirm. If you already added **Pulse**, refresh the marketplace.

![Illustration of Add marketplace and the Codex Pulse repository URL](docs/marketplace-en.svg)

#### 3–4　Install and run the installer

3. In the **Pulse** marketplace, search for **Codex Pulse Installer** and select **Install**.
4. Open a **new chat**, type `@` in the composer, select **Install Codex Pulse** and send “Install Codex Pulse on this computer.” Approve the download and installation when prompted. On Windows, follow the Setup wizard to finish.

![Illustration of Codex Pulse Installer and the Install Codex Pulse skill in a new chat](docs/installer-en.svg)

**Look for the badge** beside the model name at the bottom right of a local Codex chat. On Mac, a white icon also appears in the menu bar. Drag the badge to adjust its position. Monitoring works without Accessibility access.

> The plugin installs the desktop app. Complete step 4 to see the badge. If the skill is missing, refresh Plugins and open another chat.

<a id="standalone"></a>

### Install directly

If you don’t see **Add marketplace**, download the same desktop app below. Choose one installation method. No developer tools are needed.

| Platform | Download | Installation |
| --- | --- | --- |
| macOS 13+ · Apple silicon / Intel | [**Download DMG**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | Open the DMG, drag **Codex Pulse** into **Applications** and open it from there. |
| Windows 10 / 11 · x64 preview | [**Download EXE**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | Double-click **Codex-Pulse-Setup.exe** and follow Setup. Reopen the app from the Start menu. |

The Windows installer is unsigned and may trigger a system warning.

#### Mac only · If Apple cannot verify the app

The Mac app is not notarized. The DMG includes [first-launch instructions](mac/First-Open.txt).

1. Open **Codex Pulse** from Applications. Dismiss the verification alert.
2. Only if you trust the download from the [project release](https://github.com/shaobeichen/codex-pulse/releases), go to **Apple menu → System Settings → Privacy & Security** and scroll to **Security**.
3. Next to **Codex Pulse**, click **Open Anyway** and confirm. If the option is missing, try opening the app again.

## Reading a fingerprint check

**Check now · 1 request** asks your signed-in Codex CLI for a single number sequence in a separate session. Pulse runs [ModelTrace Guard](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) and [Dubias](https://github.com/Ikaleio/dubias/tree/a83878c97a1f4a99168e02ad1b4f760ea99dde1e) locally on that same sequence. It sends no chat history and never retries automatically.

| Result | Meaning |
| --- | --- |
| Consistent | Both rank the selected model first and Guard’s compatibility threshold is met. |
| Mismatch signal | Both rank the same alternative first and Guard’s difference thresholds are met. Review the result. |
| Inconclusive, conflicting or atypical | Pulse hides the percentage. Exact reference replays also yield no conclusion. |

**What does 76.9% mean?** It is the weight ModelTrace Guard assigned to the leading candidate in the example. With one sample, Dubias returns a ranking without a percentage. The percentage cannot tell you the odds of model substitution or quality degradation. [Scoring rules and offline verification](docs/fingerprint.md) · [Dubias website](https://lm.ikale.io/)

## Usage notes

- **Session scope.** Pulse follows the most recently written local Codex main session. Check the session ID under More when working in parallel. Browser chats on ChatGPT are outside its scope.
- **Privacy and quota.** Monitoring reads `$CODEX_HOME/sessions` locally, typically `~/.codex/sessions`. Pulse sends neither chats nor keys to the fingerprint projects. Active checks require an OpenAI GPT model in the reference bank. The independent CLI request ignores user configuration, so custom proxy routing may differ. A probe cannot identify the server behind an earlier reply.
- **Mac menu bar.** Right-click to toggle Open at Login, open [Settings](docs/settings-en.png) or quit. Drag the badge to move it. Only automatic positioning needs [Accessibility](docs/guide-en.png). More also offers a reasoning quiz (one request) and a separate three-sample ModelTrace check (three requests).
- **Language.** Pulse follows the system language and supports English, Simplified Chinese and Japanese. Other languages default to English.

[Source and build scripts](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [Third-party notices](NOTICE)

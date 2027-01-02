<p align="center">
  <img src="docs/banner.svg" alt="Codex Pulse" width="100%">
</p>

<h1 align="center"><img src="docs/wordmark.svg" alt="Codex Pulse" width="242" height="40"></h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="https://github.com/shaobeichen/codex-pulse/releases/latest"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.8-3268d4"></a>
  <a href="LICENSE"><img alt="GPL-2.0-only" src="https://img.shields.io/badge/license-GPL--2.0--only-217a65"></a>
  <a href="#download"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="#download"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Is Codex getting dumber?** If Codex quality has degraded, Codex Pulse helps you spot missed instructions in local replies on macOS and Windows. Hover over the badge beside the model name to see what went wrong, or click for details. Routine monitoring uses no extra requests. Choose **Check now** to compare model fingerprints.

<p align="center">⭐ A star would make our day &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star on GitHub</a></p>

<p align="center"><a href="https://shaobeichen.github.io/codex-pulse/#check">Diagnose a quality regression</a> · <a href="https://shaobeichen.github.io/codex-pulse/#test">Try a repeatable Codex test</a></p>

## Preview

<p align="center"><img src="docs/pulse-en.png" width="354" alt="Codex Pulse showing no quality warnings and a fingerprint consistent with the selected model"></p>

🟢 No issue flagged　🟡 Review suggested　🔴 Quality warning　·　[Expanded panel](docs/options-en.png)

Simulated result. The color reflects local quality checks. The fingerprint below shows which model the generated numbers most closely resemble.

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
4. Open a **new chat**, type `@` in the composer, select **Install Codex Pulse** and send “Install Codex Pulse on this computer.” Approve the download and installation when prompted. On Windows, select the language in the first Setup dialog and finish installation.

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

**Windows language selection.** Setup preselects the Windows display language when supported. Choose English, 简体中文 or 日本語 in the first dialog. To change the app language later, quit Pulse and run the EXE above again. No uninstall is needed.

The Windows installer is unsigned and may trigger a system warning.

#### Mac only · If Apple cannot verify the app

The Mac app is not notarized. The DMG includes [first-launch instructions](mac/First-Open.txt).

1. Open **Codex Pulse** from Applications. Dismiss the verification alert.
2. Only if you trust the download from the [project release](https://github.com/shaobeichen/codex-pulse/releases), go to **Apple menu → System Settings → Privacy & Security** and scroll to **Security**.
3. Next to **Codex Pulse**, click **Open Anyway** and confirm. If the option is missing, try opening the app again.

## Has Codex been nerfed or dumbed down?

If Codex got worse after an update, compare the same task on the same commit with the same model, reasoning effort and tool access. Record the test command, exit code and missed instructions. A slower reply and a failed test measure different things.

- **Codex gets dumber in long chats.** Run the [same prompt with a known answer](https://shaobeichen.github.io/codex-pulse/#test) in a fresh chat and the original thread. Compare the values, order and output format.
- **Codex is ignoring instructions or skipping tests.** Check the execution log for the command and its result. A missing dependency can prevent a test from running.
- **You suspect a model downgrade.** Check routing records if available. A new fingerprint cannot identify the model that handled an earlier request.

## Reading a fingerprint check

Choose **Check now** to see one leading candidate and a verdict. Pulse uses three independent requests through the signed-in Codex CLI. These consume quota and exclude chat history. Routine monitoring never triggers a probe.

| Result | Meaning |
| --- | --- |
| Matches selection | Both scorers rank the selected model first with supporting evidence. |
| Possible mismatch | Both point to another model. Review the result. |
| Likely match / Mixed evidence | The leading candidate is shown with limited support or conflicting rankings. |
| Invalid, atypical or repeated sample | No reliable result is available. Pulse withholds the ranking. |

The **94.1%** example shows the top candidate’s relative weight in the Dubias library. ModelTrace Guard cross-checks the result. This value cannot quantify the likelihood of a quality drop or a model switch. [Scoring and offline verification](docs/fingerprint.md)

## Usage notes

- **Session scope.** Pulse follows the most recently written local Codex main session. Parallel work can change which session appears. Browser chats on ChatGPT are outside its scope.
- **Privacy and quota.** Monitoring reads `$CODEX_HOME/sessions` locally, typically `~/.codex/sessions`. Pulse sends neither chats nor keys to the fingerprint projects. Active checks require an OpenAI GPT model in the reference bank. The independent CLI request ignores user configuration, so custom proxy routing may differ. A probe cannot identify the server behind an earlier reply.
- **Controls.** Use More options to pause monitoring or hide the badge. On Mac, right-click the menu bar icon to toggle Open at Login, open [Settings](docs/settings-en.png) or quit. Drag the badge to move it. Only automatic positioning needs [Accessibility](docs/guide-en.png).
- **Language.** By default, Pulse follows the system language and supports English, Simplified Chinese and Japanese. Other languages default to English.

[Source and build scripts](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [Third-party notices](NOTICE)

<h1 align="center"><img src="plugins/codex-pulse/assets/pulse.png" width="34" alt=""> Codex Pulse</h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="mac/Info.plist"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.1-3268d4"></a>
  <a href="install-mac.command"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="Codex-Pulse-Windows.cmd"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Codex 降智了吗？** 看模型名旁的浮标。悬停看原因，点开看本轮质量和最匹配的模型指纹。日常监测在本机完成，**不额外消耗模型额度**。

| 安装方式 | 怎么选 |
| --- | --- |
| [直接安装](#direct) | [下载源码 ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip)，在 Mac 上本地编译，Windows 上解压运行 |
| [从 Codex 插件安装](#installer) | 添加项目的插件市场，选择 **Codex Pulse Installer**，再让 Codex 安装同一个桌面浮标 |

<p align="center"><img src="docs/pulse-zh.png" width="354" alt="Codex 降智检测模拟示例，能力快测答对 2/4 题，指纹第一名的库内权重为 91.5%"></p>

上图是模拟结果。🟢 未见降智迹象 · 🟡 需要复核 · 🔴 明显异常。[查看展开后的面板](docs/options-zh.png)

<a id="direct"></a>

## 方式一 · 直接安装

### macOS 13 及以上

先安装 Apple 命令行工具，缺少时运行 `xcode-select --install`。

已下载 ZIP 的用户，在解压后的项目目录打开终端，执行 `sh install-mac.command`。也可以直接用 Git 安装。

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
./install-mac.command
```

应用会在本机编译、签名并启动，位置为 `~/Applications/Codex Pulse.app`。无需管理员权限、Node.js 或单独的 API Key。应用未经过 Apple 公证。菜单栏也能打开面板，点击 **更多功能** 可暂停、管理提醒、调整浮标或运行独立指纹检测。

### Windows 10 / 11 预览版

1. 安装带 Tk 的 [Python 3.10+](https://www.python.org/downloads/windows/)。数字指纹评分还需 [Node.js 22+](https://nodejs.org/)。
2. [下载 ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip)，完整解压，双击 [Codex-Pulse-Windows.cmd](Codex-Pulse-Windows.cmd)，或在项目目录运行 `py -3 windows/app.py`。
3. 打开 Codex 对话，点击模型旁的浮标。最小化面板仍会监测。Windows 提供本地检查和两项快捷提示词，独立 CLI 抽测仅限 Mac。

<a id="installer"></a>

## 方式二 · 从 Codex 插件安装

1. 在 Codex 桌面端打开 **插件 → 添加 → 添加插件市场**，粘贴 `https://github.com/shaobeichen/codex-pulse.git`。如果已经添加过 Pulse，先刷新市场。
2. 搜索并安装 **Codex Pulse Installer**。在新对话里选择该插件的 **Install Codex Pulse** 技能，发送「请在这台电脑上安装 Codex Pulse 桌面浮标」。
3. 按提示允许下载和安装。安装器校验源码后启动 App。打开一条本机 Codex 对话，查看模型旁的浮标。位置有偏差可以直接拖动。

**安装插件后还要调用一次安装技能。** 两种方式的系统要求相同。Mac 安装技能会用到 Apple 命令行工具里的 Python 3。Windows 版安装到 `%LOCALAPPDATA%\Programs\Codex Pulse`。装好后可以停用 Installer，无需启用 Hooks。

<details>
<summary>用 Codex CLI 添加安装器</summary>

```sh
codex plugin marketplace add https://github.com/shaobeichen/codex-pulse.git
codex plugin add codex-pulse-installer@pulse-local
```

已添加过市场时，将第一行换为 `codex plugin marketplace upgrade pulse-local`。然后在新对话里调用 `$codex-pulse-installer:install-codex-pulse`。

</details>

两端都需要 Codex 在本机写入会话记录。启动时跟随系统语言，支持简体中文、英语、日本語，其他语言默认英语。切换语言后重新启动 Pulse。

<p align="center">⭐ 顺手留颗 Star，作者能高兴一整天 &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">行，给你一颗 Star</a></p>

## ✨ Codex Pulse 能看出什么？

| 浮标 | 什么时候会看到 | 接下来怎么做 |
| --- | --- | --- |
| 🟢 未见降智迹象 | 本轮未触发质量提醒，或能力快测答对 4 题 | 照常使用，重要答案仍需核对 |
| 🟡 疑似轻度降智 | 漏掉一次明确要求、回复为空、不同问题重复同一长回答，或快测错 1 题 | 把遗漏的条件单独再问一遍 |
| 🔴 明显异常，疑似降智 | 本轮漏要求，且最近 5 次可核验回复中至少 2 次漏要求，或快测错了至少 2 题 | 同样设置开个新对话，换一道等难度的题对照 |
| ⚪ 等待或暂停 | 还没有可用回复、请求中断或暂停监测 | 检查会话和本地记录 |

Codex 降智检测只依据本机能观察到的信号。长对话、上下文压缩、切换模型、指纹不匹配都不会单独让质量灯变红。绿灯只表示规则没发现异常。Pulse 无法验证所有答案，也看不到服务端实际分配的算力或隐藏路由。

**指纹有 91.5%，怎么还亮红灯？** 这张模拟图里，数字样本最像所选模型，但四道推理题只答对了两道。一个看输出特征，一个看答题表现，两件事可以同时发生。

## ⚡ 三个常用操作

- **能力快测**（Mac）只需确认一次，发送 **1 次独立请求**。随机出四道题，本机判分。格式不符会提示无法评分。
- **鹈鹕生图** 把[多层骑乘动画提示词](shared/prompts.json)放入草稿。自己看每一层有没有骑对，画面不会自动计分。
- **数字指纹** 在当前聊天发送一题，等回答完成再点下一题。前两份有效样本显示初步第一名和进度，集齐三份才显示百分比。只显示最像的一个模型。

> 创建一个HTML，内容是SVG绘制一个鹈鹕骑骑士骑菠萝骑外星人骑北极熊骑东北虎骑小米su7骑自行车的2D动画，你不需要任何测试

**两项快捷提示词都不会自动发送。** Mac 不开辅助功能也能用，点击复制后按 **⌘V**，或拖入支持文本拖放的输入框。想直接填入，点[设置自动填入](docs/guide-zh.png)，打开「系统设置 → 隐私与安全性 → 辅助功能」，开启 Codex Pulse。Windows 自动填入受限时按 **Ctrl+V**。填入可能覆盖剪贴板，发出草稿后按正常聊天计费。

## 💬 常见问题

**91.5% 是换模型的概率吗？** 它表示第一名在本地 ModelTrace 库 23 个候选中的相对权重。其他模型可能不在库里。即使权重很高，标有「未达阈值」仍表示证据不足。采样参考 [Dubias](https://lm.ikale.io/)，评分在本地完成，和网站结果可能不同。

**为什么切到另一个对话，浮标没跟过去？** Pulse 跟踪最近写入的本机主会话。并行使用 CLI 时，点 **更多功能** 核对会话编号末六位。普通 ChatGPT 网页不在范围内。模型按钮位置按窗口估算，偏移时可拖动校准。

**怎么试一下？** 发送「只输出 JSON 数组，列出三种水果。」如果回答带解释或返回对象，Pulse 会提示格式不符。通过格式检查也可能答错内容。

<details>
<summary>检测细节、额度与隐私</summary>

- 日常检查在内存中处理 `$CODEX_HOME/sessions`（默认 `~/.codex/sessions`）的本地记录，可能包含对话与命令。日志缺失、截断、格式变化或多任务并行可能造成误报与漏报。不会向 Dubias 上传聊天或密钥。
- 数字题依次要求 307、319、331 个 1 到 355 的整数。同一会话、模型、提供方、推理设置下，30 分钟内的有效样本可合并，重复数组不计入。前文可能影响后续回答。
- Mac 通过登录的 Codex CLI 对支持的 OpenAI GPT 模型做独立抽测。确认后才用额度，快测 1 次请求，独立指纹 3 次。使用临时只读目录，忽略用户配置，不附带原聊天和项目。自定义代理或路由可能与当前对话不同，不能用它验证之前某一条回复。
- Windows 结果保留在内存。Mac 在本机保留浮标和通知偏好，最多缓存 12 条抽测摘要，包括会话标识、模型设置、时间、错题序号或指纹结果。同会话同设置只使用 30 分钟内的结果。

</details>

## 🛠 更新与开发

更新前先退出桌面版，把旧应用或目录移走，再按上面的任一方式安装。Mac 可在「活动监视器」退出 `CodexPulse`。卸载时移除应用或解压目录。旧版[聊天提醒插件](docs/plugin.md)与安装器相互独立，使用桌面浮标时可停用旧版，避免重复提示。

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

测试使用模拟数据。Python 测试可单独运行 `python3 -m unittest discover -s tests -v`，完整指纹测试需要 Node.js 22+。查看[判定逻辑](mac/Assessment.swift)和 [Windows 实现](windows/monitor.py)。

## 🤝 致谢

感谢 [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) 提供指纹库与评分器，保留[原许可](vendor/ModelTrace/LICENSE)和[来源记录](vendor/ModelTrace/provenance.json)。快捷采样参考 [Dubias](https://github.com/Ikaleio/dubias)。Codex Pulse 是独立项目。

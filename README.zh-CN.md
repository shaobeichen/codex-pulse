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

**Codex Pulse 是一款 Codex 降智检测工具。** 模型名旁的浮标会提示本轮回答是否漏了要求。鼠标悬停看原因，点击查看详情。想知道输出最像哪个模型，可以点击「一键检测」。日常监测在本机完成，**不额外消耗模型额度**。

<p align="center">⭐ 顺手留颗 Star，作者能高兴一整天 &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">行，给你一颗 Star</a></p>

## 界面展示

<p align="center"><img src="docs/pulse-zh.png" width="354" alt="Codex 降智检测模拟示例，能力快测答对 2/4 题，指纹第一名的库内权重为 91.5%"></p>

上图是模拟结果。🟢 未见降智迹象 · 🟡 需要复核 · 🔴 明显异常。[查看展开后的面板](docs/options-zh.png)

<a id="download"></a>

## 安装入口

**推荐通过 Codex 安装。** Mac 和 Windows 都可以用同一个链接。复制下面一行，粘贴到 Codex 的「添加插件市场」里。

```text
https://github.com/shaobeichen/codex-pulse.git
```

[跟着图示安装](#installer)　·　[直接下载 Mac 或 Windows 版](#standalone)

<a id="installer"></a>

## 通过 Codex 安装（推荐）

### 1–2　添加 Pulse 插件市场

1. 在 ChatGPT 桌面端打开 Codex，点左侧的 **插件**，再点右上角的 **添加 → 添加插件市场**。
2. 把上面的链接粘贴到地址栏，确认添加。已经添加过 **Pulse** 的用户，点刷新即可。

![操作示意图，打开「添加插件市场」并粘贴 Codex Pulse 仓库链接](docs/marketplace-zh.svg)

### 3–4　安装并运行安装器

3. 在插件页选择 **Pulse** 市场，搜索 **Codex Pulse Installer**，点 **安装**。认准名称末尾的 **Installer**。列表里的 **Codex Pulse** 只提供旧版文字提醒。
4. **新建对话**，在输入框键入 [`@`](https://learn.chatgpt.com/docs/plugins)，选择 **Install Codex Pulse** 技能，发送「请帮我安装 Codex Pulse」。按提示确认下载和安装。Windows 上请跟着安装向导完成最后一步。

![操作示意图，安装 Codex Pulse Installer 后在新聊天中选择 Install Codex Pulse](docs/installer-zh.svg)

**看到图标就装好了。** 打开一条本机 Codex 对话，在输入框右下角、模型名左侧找浮标。Mac 顶部菜单栏也有白色图标。浮标可以拖动，日常监测无需开启辅助功能。

> 只添加市场或安装插件，还不会出现浮标。运行一次安装技能后，桌面应用就能独立运行，可以停用安装器。找不到技能时，刷新插件页并重新打开一个新对话。

<a id="standalone"></a>

## 单独下载安装

如果客户端没有「添加插件市场」，可以直接安装同一个桌面应用。选一种方式即可，无需另外安装开发工具。

| 平台 | 下载安装包 | 安装方法 |
| --- | --- | --- |
| macOS 13+ · Apple 芯片 / Intel | [**下载 DMG**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | 打开 DMG，将 **Codex Pulse** 拖到 **Applications（应用程序）**，再从那里打开它。 |
| Windows 10 / 11 · x64 预览版 | [**下载 EXE**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | 双击 **Codex-Pulse-Setup.exe**，按向导完成安装。以后可从开始菜单打开。 |

#### 仅限 Mac · 首次打开时提示无法验证？

Mac 版尚未经过 Apple 公证。DMG 内附有[首次打开说明](mac/First-Open.txt)。

1. 从「应用程序」打开 **Codex Pulse**。如果提示 Apple 无法验证，点 **好**。
2. 仅当你确认下载自本项目的 [GitHub 发布页](https://github.com/shaobeichen/codex-pulse/releases)并信任它时，打开 ** → 系统设置 → 隐私与安全性**，向下滚动到 **安全性**。
3. 在 **已阻止使用 Codex Pulse** 旁点 **仍要打开**，按提示确认。没看到这项时，重新尝试打开应用再查看。

无需更改全局安全设置。如果系统明确报告文件损坏或恶意软件，请停止安装。[Apple 官方指引](https://support.apple.com/zh-cn/102445)

Windows 安装包未签名，首次运行可能出现系统提示。

## 其他说明

两端都需要 Codex 在本机写入会话记录。默认跟随系统语言，支持简体中文、英语和日语，其他语言默认英语。

### Mac 菜单栏

左键点白色图标查看监测结果。右键可切换 **登录时启动**（默认开启）、打开[设置](docs/settings-zh.png)或 **退出 Codex Pulse**。退出只关闭本次运行。

在设置里切换语言会立即更新面板和引导。还可开关浮标、异常通知，或重置拖动过的浮标。只有自动定位需要[辅助功能权限](docs/guide-zh.png)。授权后 Pulse 自动检查是否生效，必要时重启自身。也可以手动拖动浮标。

### ✨ Codex Pulse 能看出什么？

| 浮标 | 什么时候会看到 | 接下来怎么做 |
| --- | --- | --- |
| 🟢 未见降智迹象 | 本轮未触发质量提醒，或能力快测答对 4 题 | 照常使用，重要答案仍需核对 |
| 🟡 疑似轻度降智 | 漏掉一次明确要求、回复为空、不同问题重复同一长回答，或快测错 1 题 | 把遗漏的条件单独再问一遍 |
| 🔴 明显异常，疑似降智 | 本轮漏要求，且最近 5 次可核验回复中至少 2 次漏要求，或快测错了至少 2 题 | 同样设置开个新对话，换一道等难度的题对照 |
| ⚪ 等待或暂停 | 还没有可用回复、请求中断或暂停监测 | 检查会话和本地记录 |

Codex 降智检测只依据本机能观察到的信号。长对话、上下文压缩、切换模型、指纹不匹配都不会单独让质量灯变红。绿灯只表示规则没发现异常。Pulse 无法验证所有答案，也看不到服务端实际分配的算力或隐藏路由。

**指纹有 91.5%，怎么还亮红灯？** 这张模拟图里，数字样本最像所选模型，但四道推理题只答对了两道。一个看输出特征，一个看答题表现，两件事可以同时发生。

### ⚡ 一键检测

点击模型指纹下的 **一键检测 · 1 次请求**，立即向已登录的 Codex CLI 提交一道独立采样题。消耗一次请求额度，不附带当前对话，不会自动重试。面板只列出本地指纹库中最相似的模型及相对权重。单份样本仅供参考。

[更多功能](docs/options-zh.png)里保留 Mac 的 **能力快测**（1 次请求，4 道题）和 **独立指纹检测**（3 次请求），均需另行确认。日常监测不发请求。

### 💬 常见问题

**91.5% 是换模型的概率吗？** 它表示第一名在本地 ModelTrace 库 23 个候选中的相对权重。其他模型可能不在库里。即使权重很高，标有「未达阈值」仍表示证据不足。采样参考 [Dubias](https://lm.ikale.io/)，评分在本地完成，和网站结果可能不同。

**为什么切到另一个对话，浮标没跟过去？** Pulse 跟踪最近写入的本机主会话。并行使用 CLI 时，点 **更多功能** 核对会话编号末六位。普通 ChatGPT 网页不在范围内。模型按钮位置按窗口估算，偏移时可拖动校准。

**怎么试一下？** 发送「只输出 JSON 数组，列出三种水果。」如果回答带解释或返回对象，Pulse 会提示格式不符。通过格式检查也可能答错内容。

<details>
<summary>检测细节、额度与隐私</summary>

- 日常检查在内存中处理 `$CODEX_HOME/sessions`（默认 `~/.codex/sessions`）的本地记录，可能包含对话与命令。日志缺失、截断、格式变化或多任务并行可能造成误报与漏报。不会向 Dubias 上传聊天或密钥。
- 主动检测需要本机已登录的 Codex CLI（Windows 需可用的 codex.exe）。一键检测仅支持库内的 OpenAI GPT 模型。使用临时只读工作区，忽略用户配置，实际路由可能和自定义代理不同。它不能证明历史回复由哪个模型生成。
- Windows 结果保留在内存。Mac 在本机保留浮标和通知偏好，最多缓存 12 条抽测摘要，包括会话标识、模型设置、时间、错题序号或指纹结果。同会话同设置只使用 30 分钟内的结果。

</details>

### 🛠 更新与开发

更新时先退出 Pulse，Mac 用新版替换原位置的应用，Windows 重新运行安装包。Mac 可右键点菜单栏图标，选择「退出 Codex Pulse」，卸载时将应用移到废纸篓。Windows 在「设置 → 应用」里卸载。使用过旧版[聊天提醒插件](docs/plugin.md)的用户可以停用它，避免重复提醒。

<details>
<summary>开发者构建与测试</summary>

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

测试使用模拟数据。Python 测试可单独运行 `python3 -m unittest discover -s tests -v`，完整指纹测试需要 Node.js 22+。查看[判定逻辑](mac/Assessment.swift)和 [Windows 实现](windows/monitor.py)。

</details>

### 🤝 致谢

感谢 [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) 提供指纹库与评分器，保留[原许可](vendor/ModelTrace/LICENSE)和[来源记录](vendor/ModelTrace/provenance.json)。采样方法参考 [Dubias](https://github.com/Ikaleio/dubias)。Codex Pulse 是独立项目。

### 许可证

Codex Pulse 自有代码采用 [GNU GPL v2.0 only](LICENSE)。第三方组件保留原许可，见 [NOTICE](NOTICE)。[下载对应源码和构建脚本](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip)。

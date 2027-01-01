<p align="center">
  <img src="docs/banner.svg" alt="Codex Pulse" width="100%">
</p>

<h1 align="center"><img src="docs/wordmark.svg" alt="Codex Pulse" width="242" height="40"></h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="https://github.com/shaobeichen/codex-pulse/releases/latest"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.3-3268d4"></a>
  <a href="#download"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="#download"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Codex Pulse 是一款 Codex 降智检测工具。** 模型名旁的浮标会提示本轮回答是否漏了要求。鼠标悬停看原因，点击查看详情。想知道输出最像哪个模型，可以手动测数字指纹。日常监测在本机完成，**不额外消耗模型额度**。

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

Mac 版尚未经过 Apple 公证，Windows 安装包未签名。首次打开可能出现系统提示。仅在确认来源后继续。 [Apple 安全提示说明](https://support.apple.com/zh-cn/102445)

## 其他说明

两端都需要 Codex 在本机写入会话记录。启动时跟随系统语言，支持简体中文、英语、日本語，其他语言默认英语。切换语言后重新启动 Pulse。

### ✨ Codex Pulse 能看出什么？

| 浮标 | 什么时候会看到 | 接下来怎么做 |
| --- | --- | --- |
| 🟢 未见降智迹象 | 本轮未触发质量提醒，或能力快测答对 4 题 | 照常使用，重要答案仍需核对 |
| 🟡 疑似轻度降智 | 漏掉一次明确要求、回复为空、不同问题重复同一长回答，或快测错 1 题 | 把遗漏的条件单独再问一遍 |
| 🔴 明显异常，疑似降智 | 本轮漏要求，且最近 5 次可核验回复中至少 2 次漏要求，或快测错了至少 2 题 | 同样设置开个新对话，换一道等难度的题对照 |
| ⚪ 等待或暂停 | 还没有可用回复、请求中断或暂停监测 | 检查会话和本地记录 |

Codex 降智检测只依据本机能观察到的信号。长对话、上下文压缩、切换模型、指纹不匹配都不会单独让质量灯变红。绿灯只表示规则没发现异常。Pulse 无法验证所有答案，也看不到服务端实际分配的算力或隐藏路由。

**指纹有 91.5%，怎么还亮红灯？** 这张模拟图里，数字样本最像所选模型，但四道推理题只答对了两道。一个看输出特征，一个看答题表现，两件事可以同时发生。

### ⚡ 三个常用操作

- **能力快测**（Mac）只需确认一次，发送 **1 次独立请求**。随机出四道题，本机判分。格式不符会提示无法评分。
- **鹈鹕生图** 把[多层骑乘动画提示词](shared/prompts.json)放入草稿。自己看每一层有没有骑对，画面不会自动计分。
- **数字指纹** 在当前聊天发送一题，等回答完成再点下一题。前两份有效样本显示初步第一名和进度，集齐三份才显示百分比。只显示最像的一个模型。

> 创建一个HTML，内容是SVG绘制一个鹈鹕骑骑士骑菠萝骑外星人骑北极熊骑东北虎骑小米su7骑自行车的2D动画，你不需要任何测试

**两项快捷提示词都不会自动发送。** Mac 不开辅助功能也能用，点击复制后按 **⌘V**，或拖入支持文本拖放的输入框。想直接填入，点[设置自动填入](docs/guide-zh.png)，打开「系统设置 → 隐私与安全性 → 辅助功能」，开启 Codex Pulse。Windows 自动填入受限时按 **Ctrl+V**。填入可能覆盖剪贴板，发出草稿后按正常聊天计费。

### 💬 常见问题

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

### 🛠 更新与开发

更新时先退出 Pulse，Mac 用新版替换原位置的应用，Windows 重新运行安装包。Mac 可在「活动监视器」退出 `CodexPulse`，卸载时将应用移到废纸篓。Windows 在「设置 → 应用」里卸载。使用过旧版[聊天提醒插件](docs/plugin.md)的用户可以停用它，避免重复提醒。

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

感谢 [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) 提供指纹库与评分器，保留[原许可](vendor/ModelTrace/LICENSE)和[来源记录](vendor/ModelTrace/provenance.json)。快捷采样参考 [Dubias](https://github.com/Ikaleio/dubias)。Codex Pulse 是独立项目。

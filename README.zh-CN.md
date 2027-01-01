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

**Codex Pulse 是一款本地运行的 Codex 降智检测工具。** 模型名旁的浮标会提示回答有没有漏掉明确要求。悬停看原因，点击看详情。日常监测不消耗额外额度，想核对模型指纹时再点「一键检测」。

<p align="center">⭐ 顺手留颗 Star，作者能高兴一整天 &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">行，给你一颗 Star</a></p>

## 界面展示

<p align="center"><img src="docs/pulse-zh.png" width="354" alt="Codex 降智检测面板示例，能力快测答对 2 道题，模型指纹单次相符"></p>

🟢 未见异常　🟡 建议复核　🔴 明显异常　·　[展开面板](docs/options-zh.png)

图中是模拟结果。四道题只答对两道，所以亮红灯。指纹仍可与所选模型相符，因为它衡量的是数字输出特征，无法判断答案对错。

<a id="download"></a>

## 安装入口

**推荐通过 Codex 安装。** Mac 和 Windows 都可以用同一个链接。复制下面一行，粘贴到 Codex 的「添加插件市场」里。

```text
https://github.com/shaobeichen/codex-pulse.git
```

[跟着图示安装](#installer)　·　[直接下载 Mac 或 Windows 版](#standalone)

<a id="installer"></a>

### 通过 Codex 安装

#### 1–2　添加 Pulse 插件市场

1. 在 ChatGPT 桌面端打开 Codex，点左侧的 **插件**，再点右上角的 **添加 → 添加插件市场**。
2. 把上面的链接粘贴到地址栏，确认添加。已经添加过 **Pulse** 的用户，点刷新即可。

![操作示意图，打开「添加插件市场」并粘贴 Codex Pulse 仓库链接](docs/marketplace-zh.svg)

#### 3–4　安装并运行安装器

3. 在 **Pulse** 市场搜索 **Codex Pulse Installer**，点击 **安装**。
4. **新建对话**，在输入框键入 `@`，选择 **Install Codex Pulse** 技能，发送「请帮我安装 Codex Pulse」。按提示确认下载和安装。Windows 上请跟着安装向导完成最后一步。

![操作示意图，安装 Codex Pulse Installer 后在新聊天中选择 Install Codex Pulse](docs/installer-zh.svg)

**看到图标就装好了。** 打开一条本机 Codex 对话，在输入框右下角、模型名左侧找浮标。Mac 顶部菜单栏也有白色图标。浮标可以拖动，日常监测无需开启辅助功能。

> 插件负责安装，运行第 4 步后浮标才会出现。找不到技能时，刷新插件页，再开一个对话。

<a id="standalone"></a>

### 单独下载安装

如果客户端没有「添加插件市场」，可以直接安装同一个桌面应用。选一种方式即可，无需另外安装开发工具。

| 平台 | 下载安装包 | 安装方法 |
| --- | --- | --- |
| macOS 13+ · Apple 芯片 / Intel | [**下载 DMG**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | 打开 DMG，将 **Codex Pulse** 拖到 **Applications（应用程序）**，再从那里打开它。 |
| Windows 10 / 11 · x64 预览版 | [**下载 EXE**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | 双击 **Codex-Pulse-Setup.exe**，按向导完成安装。以后可从开始菜单打开。 |

Windows 安装包未签名，首次运行可能出现系统提示。

#### 仅限 Mac · 首次打开时提示无法验证？

Mac 版尚未经过 Apple 公证。DMG 内附有[首次打开说明](mac/First-Open.txt)。

1. 从「应用程序」打开 **Codex Pulse**。如果提示 Apple 无法验证，点 **好**。
2. 仅当你确认下载自本项目的 [GitHub 发布页](https://github.com/shaobeichen/codex-pulse/releases)并信任它时，打开 ** → 系统设置 → 隐私与安全性**，向下滚动到 **安全性**。
3. 在 **已阻止使用 Codex Pulse** 旁点 **仍要打开**，按提示确认。没看到这项时，重新尝试打开应用再查看。

## 一键检测怎么看？

点击 **一键检测 · 1 次请求**，Pulse 通过已登录的 Codex CLI 发起一次独立采样，不附带聊天内容。它把同一组数字交给本地运行的 [ModelTrace Guard](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) 和 [Dubias](https://github.com/Ikaleio/dubias/tree/a83878c97a1f4a99168e02ad1b4f760ea99dde1e)，不会自动重试。

| 面板提示 | 如何理解 |
| --- | --- |
| 单次相符 | 两套算法的第一名都是所选模型，且达到 Guard 的相符条件。 |
| 单次差异 | 两套算法都把另一个模型排在第一，且达到 Guard 的差异条件。建议复核。 |
| 证据不足、排名不一致或样本异常 | 暂时无法判断，隐藏百分比。与库中记录完全重复的样本也会被标记。 |

**76.9% 是什么？** 图中显示的是 ModelTrace Guard 给第一名的权重。Dubias 单份样本只给排名。这个数值不能解释成降智或换模型的概率。[查看算法、判定阈值和离线验证](docs/fingerprint.md) · [Dubias 官网](https://lm.ikale.io/)

## 使用说明

- **会话范围**　浮标跟踪最近写入本地日志的 Codex 主会话。并行工作时，展开「更多功能」核对会话编号。普通 ChatGPT 网页不在监测范围内。
- **额度与隐私**　日常监测在本机读取 `$CODEX_HOME/sessions`，默认目录为 `~/.codex/sessions`。聊天和密钥不会发给指纹项目。一键检测仅支持指纹库内的 OpenAI GPT 模型，独立请求忽略用户配置，可能与自定义代理走不同路由，无法证明之前的回答由哪个模型生成。
- **Mac 菜单栏**　右键可切换登录时启动、打开[设置](docs/settings-zh.png)或退出。浮标可以拖动，只有自动定位需要[辅助功能权限](docs/guide-zh.png)。在「更多功能」里还可单独运行能力快测（1 次请求）或 ModelTrace 三样本检测（3 次请求）。
- **语言**　跟随系统显示简体中文、英语或日语。其他语言默认显示英语。

[源代码与构建脚本](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [第三方声明](NOTICE)

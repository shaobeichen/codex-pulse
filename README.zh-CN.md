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

**Codex Pulse 是一款本地运行的 Codex 降智检测工具。** 模型名旁的浮标会提示回答有没有漏掉明确要求。悬停看原因，点击看详情。日常监测不消耗额外额度，想核对模型指纹时再点「一键检测」。

<p align="center">⭐ 顺手留颗 Star，作者能高兴一整天 &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">行，给你一颗 Star</a></p>

<p align="center"><a href="https://shaobeichen.github.io/codex-pulse/zh/#check">Codex 降智怎么判断？从指令遗漏到模型切换的排查步骤</a> · <a href="https://shaobeichen.github.io/codex-pulse/zh/#test">Codex 变笨了？试一道可复核的测试题</a></p>

## 界面展示

<p align="center"><img src="docs/pulse-zh.png" width="354" alt="Codex Pulse 面板显示本轮未触发提醒，模型指纹与所选模型相符"></p>

🟢 未见异常　🟡 建议复核　🔴 明显异常　·　[展开面板](docs/options-zh.png)

上图为模拟结果。上方颜色提示本轮回答质量，下方指纹显示采样结果最像哪个模型。两者独立判断。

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
4. **新建对话**，在输入框键入 `@`，选择 **Install Codex Pulse** 技能，发送「请帮我安装 Codex Pulse」。按提示确认下载和安装。Windows 会弹出语言选择框，确认「简体中文」后按向导完成安装。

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

**Windows 语言选择**　安装向导会根据系统显示语言预选。需要改成中文时，在第一个窗口选择 **简体中文**。已安装的用户请先退出 Codex Pulse，再运行上方的 EXE 选择语言，无需卸载。

Windows 安装包未签名，首次运行可能出现系统提示。

#### 仅限 Mac · 首次打开时提示无法验证？

Mac 版尚未经过 Apple 公证。DMG 内附有[首次打开说明](mac/First-Open.txt)。

1. 从「应用程序」打开 **Codex Pulse**。如果提示 Apple 无法验证，点 **好**。
2. 仅当你确认下载自本项目的 [GitHub 发布页](https://github.com/shaobeichen/codex-pulse/releases)并信任它时，打开 ** → 系统设置 → 隐私与安全性**，向下滚动到 **安全性**。
3. 在 **已阻止使用 Codex Pulse** 旁点 **仍要打开**，按提示确认。没看到这项时，重新尝试打开应用再查看。

## 一键检测怎么看？

点击 **一键检测**，直接看排名第一的模型和结论。Pulse 在后台通过已登录的 Codex CLI 独立采样 3 次，消耗相应额度，不附带聊天内容。日常监测不会自动采样。

| 显示结果 | 如何理解 |
| --- | --- |
| 与所选模型相符 | 两套算法都把所选模型排在第一，且有足够证据支持。 |
| 疑似模型不符 | 两套算法都指向另一个模型，建议复核。 |
| 最相似 / 结果有分歧 | 显示最可能的候选，证据有限或两套算法的排名不同。 |
| 样本无效、异常或重复 | 本次没有可靠结果，不展示猜测。 |

图中的 **94.1%** 是 Dubias 指纹库中第一名的相对权重。ModelTrace Guard 参与交叉核对。这一数字不能解释成降智或换模型的概率。[检测原理与离线验证](docs/fingerprint.md)

## 使用说明

- **会话范围**　浮标跟踪最近写入本地日志的 Codex 主会话。并行工作时可能切换到其他会话，普通 ChatGPT 网页不在监测范围内。
- **额度与隐私**　日常监测在本机读取 `$CODEX_HOME/sessions`，默认目录为 `~/.codex/sessions`。聊天和密钥不会发给指纹项目。一键检测仅支持指纹库内的 OpenAI GPT 模型，独立请求忽略用户配置，可能与自定义代理走不同路由，无法证明之前的回答由哪个模型生成。
- **菜单与设置**　「更多功能」可暂停监测或开关浮标。Mac 右键点击菜单栏图标可管理登录时启动、打开[设置](docs/settings-zh.png)或退出。浮标可手动拖动，只有自动定位需要[辅助功能权限](docs/guide-zh.png)。
- **语言**　默认跟随系统显示简体中文、英语或日语。其他语言默认显示英语。

[源代码与构建脚本](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [第三方声明](NOTICE)

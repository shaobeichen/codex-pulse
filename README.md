# Codex Pulse

在 Mac 菜单栏查看最近一次 Codex 对话。模型标识或推理设置变化、同一条命令反复失败、回答漏掉明确要求时，点开图标就能看到原因。日常观察只读本机记录，不额外调用模型。

<img src="docs/menu.png" width="354" alt="模拟对话示例：两次 JSON 要求未通过，同时推理设置从 high 变为 low">

*上图使用模拟数据。Pulse 不能证明服务端暗中更换了模型，也不会把推理 Token 少直接判成能力下降。*

## 安装 Mac 菜单栏应用

需要 macOS 13 或更新版本、本机 Codex 会话记录和 Apple 命令行工具。首次安装编译工具可运行 `xcode-select --install`，等安装完成后再继续。

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
./install-mac.command
```

本地编译并签名，安装到 `~/Applications/Codex Pulse.app` 后启动。无需管理员权限、Python、Node.js 或另填 API Key。没有 Apple 开发者公证。若已安装，脚本会停止，避免覆盖旧版。

1. 在 Codex 桌面端或 CLI 正常发送消息。点屏幕顶部的波形图标，核对会话编号末六位。跟踪的是最近写入的本机主会话，可能和你前台打开的对话不同。
2. 试发「只输出 JSON 数组，列出三种水果。」收到完整回答后查看“近期要求通过”。蓝色表示观察中或未知，绿色表示本轮可检查要求通过，橙色表示建议复核，灰色表示暂停或等待。
3. 想收到横幅时点铃铛并允许 macOS 通知。默认只改变菜单栏图标。暂停可暂时停止读取，恢复会补读记录。退出后可从应用目录重新启动。

**日常使用无需安装插件。** 如果偏好在聊天事件流中看提示，或使用 Linux，可单独安装 [Python Hooks 插件](docs/plugin.md)。两者各自工作，检查项和数据存储不同。普通 ChatGPT 网页对话不在覆盖范围内。

## 检测依据

| 信号 | 如何理解 |
| --- | --- |
| 模型、推理设置 | 对比同一会话内日志记录的标识。手动切换也会提醒。 |
| 上下文压缩 | 提醒核对早期要求。多次压缩的统计是可见记录的近似值。 |
| 推理 Token | 只显示日志提供的本轮累计值。缺失、零或变化都不能证明降级。 |
| 命令执行 | 识别连续三次失败的相同命令，以及部分测试命令失败后又声称全部通过的情况。无法判断测试范围或失败原因。 |
| 明确要求 | 检查常见纯 JSON、数组或对象、禁止代码围栏、中文回复字数上限。字数按非空白字符计，含标点。只统计最近十次有明确规则且有最终回复的轮次。 |

约每 2 秒读取已知文件的新增记录，每 8 秒发现新文件。扫描 `$CODEX_HOME/sessions`（默认 `~/.codex/sessions`）最近七天有写入的 rollout 文件，在最近十个候选中寻找主会话。大文件初次读取头部元数据和末尾 16 MiB。没有日志、格式变化、超长单行、并行任务和缺失的完成事件均可能造成漏报。启发式规则也可能误解引用、条件和多轮指令。

应用不连接正在运行的 Codex App Server。只有本地记录实际出现重路由事件时才能识别它。官方 [App Server 协议](https://learn.chatgpt.com/docs/app-server) 中存在该事件，并不保证桌面端会将其写入会话文件。

## 深度检测（可选，消耗额度）

点「深度检测」，确认模型和额度提示后再开始。用本机已登录的 Codex CLI 顺序提交三次独立数字挑战，在本机用 ModelTrace 指纹库评分。只对库中有记录且来源为 OpenAI 的 GPT 模型启用。需要支持相关参数的新版 Codex CLI，自动查找 ChatGPT / Codex 应用内置版本和 Homebrew 常用路径。

- 使用临时只读工作区、`codex exec --ephemeral` 和默认 OpenAI 登录，忽略用户配置，不复制原会话或项目内容。CLI 自身的登录、系统策略和网络行为仍然生效。自定义代理、第三方提供商和原会话的后台路由可能与抽测不同。
- 三次请求会消耗当前 CLI 账号的模型额度。中途停止不会退还已发送请求的用量。样本格式不合要求就停止，证据不足时不归因。
- **结果只针对新请求。** 指纹相似度无法验证先前某条回复的模型身份、推理强度或答案正确性。项目没有独立测定误报率。

## 本地数据、更新和卸载

日常模式在内存中解析本机日志（可能包含聊天和命令），不上传会话、不写新的聊天数据库。通知偏好保存在系统设置中。菜单栏和通知可能显示模型名及检查原因。独立抽测会通过 Codex CLI 联网，临时输出文件在正常结束后清理。可选插件另有本地缓存，见[插件说明](docs/plugin.md)。

升级时退出应用，将旧版移走，在源码目录运行 `git pull --ff-only && ./install-mac.command`。卸载时退出并移除应用即可，无常驻后台服务或登录启动项。

## 开发与验证

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

构建包含本地签名验证和三组模拟数据评分。测试覆盖日志追加、截断、换文件、模型切换、答复规则、模拟 CLI 抽测与 Python 插件。测试不调用付费模型。开发测试环境为 Apple Silicon、macOS 13、Swift 5.7 和 Python 3.9+。

## 致谢

指纹库及评分器来自 [xqy2006/ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard)，保留[原 MIT 许可](vendor/ModelTrace/LICENSE)及[校验信息](vendor/ModelTrace/provenance.json)。原始文件未修改，在 JavaScriptCore 加载时移除模块导出标记并提供 Base64 解码。Codex Pulse 为独立项目。

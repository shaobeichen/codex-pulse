# Codex Pulse

在 Codex 聊天时，提示当前配置发生了什么变化、回复有没有漏掉明确要求。所有检查在本地完成，无第三方依赖，无额外模型调用。

> Pulse · 推理设置调低 high → low
>
> Pulse · 建议复核 · 要求 JSON 数组，实际类型不符 · 近 3 次明确要求有 2 次未通过 · 多次偏差，建议新开对话复测 · model-a · high

以上是模拟提示。文字提醒和短测会根据系统或终端语言选择简体中文、日语或英语。可以在启动 Codex 前设置 `PULSE_LANGUAGE=zh`、`ja` 或 `en`。

Pulse 无法确认后台路由、算力分配或模型是否被暗中降级。对开放式回答，它会给出“质量未知”。模型标识没变也不能证明回答正确。

## 安装

适用于支持插件钩子的本地 Codex CLI 和桌面端，面向 macOS / Linux。需要 Python 3.9+（含 SQLite），Codex 启动的 shell 也要能找到 `python3`。暂不包含 ChatGPT 网页版扩展。

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
sh install.sh
```

已有本地副本时，在项目目录运行最后一行即可。脚本会注册本地市场 `pulse-local` 并安装插件。请保留源码目录，便于后续更新。

1. 在桌面端「设置 → Hooks」或 CLI 的 `/hooks` 中检查来源。四个钩子都应运行 `python3 -I -S "$PLUGIN_ROOT/pulse.py"`。确认代码后再信任。未审核时 Codex 会跳过钩子。
2. 新开对话，发送「只输出 JSON 数组，列出 3 个水果。」观察开始监测和回复检查提示。客户端可能将 `systemMessage` 显示为警告或事件，显示方式取决于版本。
3. 若没有出现提示，检查 `codex plugin list -m pulse-local --json`、钩子审核状态和 Python 路径，重启桌面端后再试。更新插件后可能需要重新审核。

## 怀疑回答变差时

把下面一整行原样发给已启用插件的 Codex。插件识别题目后会独立计算答案，检查数字和顺序。

```text
Pulse 短测。给定序列 [12, 13, 15, 21, 28, 34, 43, 66]，只保留奇数，分别乘以 3 后从大到小排序。只输出 JSON 数组。
```

正确结果为 `[129,63,45,39]`。用 `python3 -I -S plugins/codex-pulse/pulse.py probe` 生成新题，复制输出到对话即可。发送题目本身会正常消耗一次对话额度。可在原对话和新对话中用相同设置对照。短测只检查简单的筛选、计算、排序和格式，无法衡量复杂编程能力。

## 何时提醒

| Codex 事件 | 检查项 |
| --- | --- |
| UserPromptSubmit | 首次显示当前模型，之后提示可见配置变化，提取本轮明确要求 |
| PostModelRequest | 提示模型标识变化和本轮首次请求失败，累计失败次数 |
| PostCompact | 提醒上下文已压缩，建议核对较早的要求 |
| Stop | 检查最终回复，显示本轮结果和同类检查最近最多五次的未通过次数 |

检查支持常见中英文纯 JSON 要求、JSON 对象或数组、禁止 Markdown 代码围栏，以及中文「不超过 50 字」等明确上限。字数按非空白字符计，含标点。短测和日常检查分开统计，同一会话最近五次同类检查中至少两次失败且本次失败时建议复测。没有可检查要求的轮次不计入。

规则可能误解转述、复杂条件或一轮内追加的要求。每轮只核对最后一次提交时识别出的规则和最终回复。配置变化可能由用户主动切换造成，请求失败也可能源自网络。插件不验证事实、测试结果或代码正确性，不会自动中止对话、修改提示词或要求模型重试。

## 数据与验证

- 脚本接收本轮钩子输入。为尽量识别推理设置，会按钩子提供的路径读取本地 JSONL 末尾及本轮提交位置附近各最多 512 KiB，只使用匹配当前轮次的设置。记录格式不稳定，缺失时显示未知。
- `$PLUGIN_DATA/pulse.sqlite` 保存会话 ID 摘要、时间、模型和推理设置、本轮 ID 及文件位置、规则参数或短测答案、失败次数和近期通过情况。不会写入完整提问、回复、请求错误原文或会话文件路径。每次处理事件时清除超过七天未活动的记录。插件不联网。
- 测试使用合成事件和临时目录。在项目根目录执行 `python3 -m unittest discover -s tests -v`。测试覆盖命令输入输出和本地状态，不代替在具体客户端审核后检查显示效果。
- 参考 [Codex Hooks](https://learn.chatgpt.com/docs/hooks) 和 [OpenAI 插件打包指南](https://developers.openai.com/plugins/build/plugins)。

卸载时执行以下命令。若还有其他插件使用此市场，保留市场即可。

```sh
codex plugin remove codex-pulse@pulse-local
codex plugin marketplace remove pulse-local
```

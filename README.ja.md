<h1 align="center"><img src="plugins/codex-pulse/assets/pulse.png" width="34" alt=""> Codex Pulse</h1>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | <a href="README.ja.md">日本語</a></p>

<p align="center">
  <a href="mac/Info.plist"><img alt="Desktop version" src="https://img.shields.io/badge/desktop-v0.7.1-3268d4"></a>
  <a href="install-mac.command"><img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-253552?logo=apple"></a>
  <a href="Codex-Pulse-Windows.cmd"><img alt="Windows 10/11 preview" src="https://img.shields.io/badge/Windows-10%20%7C%2011%20preview-0078d4"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml"><img alt="Windows CI" src="https://github.com/shaobeichen/codex-pulse/actions/workflows/windows.yml/badge.svg"></a>
  <a href="https://github.com/shaobeichen/codex-pulse/stargazers"><img alt="GitHub Stars" src="https://img.shields.io/github/stars/shaobeichen/codex-pulse?style=flat&amp;color=efb441"></a>
</p>

**Codex の回答品質が落ちた？** モデル名の横のアイコンにカーソルを合わせると警告の理由がわかります。クリックすると検査結果と最も近いモデル指紋を表示します。普段の監視は端末内で行い、**追加のモデルリクエストはありません**。

| インストール方法 | 手順 |
| --- | --- |
| [直接インストール](#direct) | [ソース ZIP](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip) をダウンロード。Mac はビルド、Windows は展開して実行 |
| [Codex 経由でインストール](#installer) | マーケットプレイスにある **Codex Pulse Installer** から同じデスクトップ版を導入 |

<p align="center"><img src="docs/pulse-ja.png" width="354" alt="Codex の回答品質チェックの模擬例。推論テストは 4 問中 2 問正解で、モデル指紋の最有力候補は 91.5%"></p>

画像は模擬例です。🟢 劣化の兆候なし · 🟡 要確認 · 🔴 品質低下の疑いが強い

<a id="direct"></a>

## 方法 1 · 直接インストール

### macOS 13 以降

Apple のコマンドラインツールがない場合は `xcode-select --install` でインストールします。

ZIP をダウンロード済みの場合は展開先で `sh install-mac.command` を実行します。Git で取得する場合は次の手順です。

```sh
git clone https://github.com/shaobeichen/codex-pulse.git
cd codex-pulse
./install-mac.command
```

ローカルでビルド・署名し、`~/Applications/Codex Pulse.app` を起動します。管理者権限、Node.js、別途 API キーの入力は不要です。Apple の公証は受けていません。メニューバーからも同じパネルを開けます。**その他の機能** から監視の一時停止、通知やアイコンの設定、独立指紋テストを利用できます。

### Windows 10 / 11 プレビュー版

1. [Tk 付き Python 3.10 以上](https://www.python.org/downloads/windows/) をインストールします。指紋の採点には [Node.js 22 以上](https://nodejs.org/) も必要です。
2. [ZIP をダウンロード](https://github.com/shaobeichen/codex-pulse/archive/refs/heads/main.zip)してすべて展開し、[Codex-Pulse-Windows.cmd](Codex-Pulse-Windows.cmd) をダブルクリックします。リポジトリ内で `py -3 windows/app.py` を実行しても起動できます。
3. Codex の会話を開き、モデル名の横のアイコンをクリックします。最小化しても監視は続きます。Windows ではローカル検査と 2 つの入力ショートカットが使えます。CLI を使う独立テストは Mac 限定です。

<a id="installer"></a>

## 方法 2 · Codex プラグインからインストール

1. Codex デスクトップ版の **プラグイン → 追加 → マーケットプレイスを追加** で `https://github.com/shaobeichen/codex-pulse.git` を入力します。Pulse を追加済みの場合はマーケットプレイスを更新します。
2. **Codex Pulse Installer** を探してインストールします。新しい会話で **Install Codex Pulse** スキルを選択し、「このパソコンに Codex Pulse デスクトップ版をインストールして」と送ります。
3. 画面の案内に従ってダウンロードとインストールを許可します。ソースの検証後にアプリが起動します。ローカルの Codex の会話を開き、必要に応じてアイコンをドラッグします。

**プラグインを追加した後に、インストール用スキルを一度実行してください。** 上記と同じ動作環境が必要です。Mac のスキルでは Apple コマンドラインツールの Python 3 を使用します。Windows のインストール先は `%LOCALAPPDATA%\Programs\Codex Pulse` です。導入後は Installer を無効にできます。Hooks の設定は不要です。

<details>
<summary>Codex CLI でインストーラーを追加する</summary>

```sh
codex plugin marketplace add https://github.com/shaobeichen/codex-pulse.git
codex plugin add codex-pulse-installer@pulse-local
```

追加済みの場合、1 行目は `codex plugin marketplace upgrade pulse-local` に変更します。新しい会話で `$codex-pulse-installer:install-codex-pulse` を実行します。

</details>

ローカルに会話ログを残す Codex が必要です。起動時にシステムの表示言語に合わせて、日本語・簡体字中国語・英語を自動選択します。その他の言語では英語を使います。言語の変更後は Pulse を再起動してください。

<p align="center">⭐ Star で応援してもらえると嬉しいです &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star を贈る</a></p>

## ✨ Codex Pulse で何がわかる？

| 表示 | 検出したこと | 次に試すこと |
| --- | --- | --- |
| 🟢 劣化の兆候なし | 品質に関する警告なし、または推論テストで全問正解 | 通常どおり使い、重要な回答は個別に確認 |
| 🟡 品質低下の可能性 | 指示の見落としが 1 回、空の回答、別の質問に同じ長文で回答、またはテストで 1 問不正解 | 見落とした条件だけを改めて指定 |
| 🔴 品質低下の疑いが強い | 今回を含め、直近の検証可能な回答 5 件で 2 回以上の指示違反、またはテストで 2 問以上不正解 | 同じ設定で新しい会話を開き、同程度の問題を比較 |
| ⚪ 待機中・一時停止中 | 回答待ち、リクエストの中断、監視の一時停止 | 会話とログを確認 |

Codex の回答品質低下の検出にはローカルで確認できる情報を使います。長い会話、コンテキスト圧縮、モデル変更、指紋の不一致だけで赤にはなりません。緑は検査範囲内で問題が見つからなかったことを示します。すべての回答の正しさやサーバー内部の経路、計算資源の割り当てまでは確認できません。

**一致度が 91.5% なのに、なぜ赤いの？** この模擬例では、数字の並びは選択したモデルに似ています。一方、推論テストでは 4 問のうち 2 問を間違えました。モデルの特徴が似ていても、正しい答えが返るとは限りません。

## ⚡ 3 つのショートカット

- **推論テスト**（Mac）は確認後に **1 回の独立リクエスト** でランダムな 4 問を送り、ローカルで採点します。形式が違う回答は採点不能と表示します。
- **ペリカン描画** は[アニメーションのプロンプト](shared/prompts.json)を下書きに入れます。誰が何に乗っているかを自分の目で確認してみてください。自動採点はしません。
- **数字テスト** は今の会話に問題を入力します。送信して最終回答を待ち、あと 2 回繰り返します。最初の 2 件では暫定首位と進捗を、3 件そろうと最有力候補 1 件とその相対値を表示します。

> ペリカンが騎士に、騎士がパイナップルに、パイナップルが宇宙人に、宇宙人がホッキョクグマに、ホッキョクグマがアムールトラに、アムールトラが Xiaomi SU7 に乗り、SU7 が自転車に乗る 2D アニメーションを SVG で描いた HTML を作成してください。テストは不要です。

**下書きは自動送信されません。** Mac では権限を追加せず、クリックでコピーして **⌘V** で貼り付けるか、対応する入力欄へドラッグできます。直接入力するには[自動入力の設定](docs/guide-ja.png)から「システム設定 → プライバシーとセキュリティ → アクセシビリティ」で Codex Pulse をオンにします。Windows で自動入力できない場合は **Ctrl+V** を使います。クリップボードの内容が上書きされることがあります。送信すると通常の会話と同じように利用枠を消費します。

## 💬 よくある質問

**91.5% はモデルが切り替わった確率ですか？** この数値はローカルの ModelTrace データに含まれる 23 候補の中で、首位のモデルが占める相対的な重みです。実際のモデルが候補に含まれない場合もあります。数値が高くても「判定保留」は証拠不足を意味します。採取方法は [Dubias](https://lm.ikale.io/) を参考にしており、ローカルでの採点結果はサイトと異なることがあります。

**別の会話の結果が出るのはなぜ？** 最後に書き込まれたローカルのメインセッションを追跡します。CLI を並行して使っている場合は **その他の機能** でセッション ID の末尾 6 文字を確認してください。通常の ChatGPT ウェブ版は対象外です。位置がずれた場合はドラッグで調整します。

**すぐに試すには？** 「JSON 配列だけを返してください。果物を 3 つ挙げてください。」と送ります。説明文やオブジェクトが返ると形式の警告が出ます。形式が正しくても中身が間違っている場合はあります。

<details>
<summary>検査の仕組み、利用枠、プライバシー</summary>

- 通常は `$CODEX_HOME/sessions`（既定は `~/.codex/sessions`）の会話やコマンドを含むログをメモリ上で解析します。ログの欠損、形式変更、並行作業で誤検知や見落としが起こり得ます。会話やキーを Dubias に送りません。
- 1 から 355 の整数を順に 307、319、331 個求めます。同じ会話、モデル、プロバイダー、推論設定で 30 分以内の異なるサンプルを集計します。以前の回答が次の回答に影響する場合があります。
- Mac の独立テストはログイン済みの Codex CLI と対応する OpenAI GPT モデルを使います。確認後に推論テストは 1 回、独立指紋テストは 3 回のリクエストを送ります。一時的な読み取り専用の作業場所を使い、ユーザー設定を無視します。元の会話やプロジェクトは送りません。独自の経路とは異なる可能性があり、過去の回答のモデルを特定することはできません。
- Windows の結果はメモリ内に保持します。Mac は表示・通知設定に加え、セッション識別子、設定、時刻、誤答番号や指紋結果を含む要約を最大 12 件保存します。同じ会話・設定の直近 30 分以内の結果だけを使用します。

</details>

## 🛠 更新と開発

更新するにはアプリを終了し、古いアプリまたはフォルダを移動して上記の方法で再インストールします。Mac ではアクティビティモニタで `CodexPulse` を終了できます。削除する場合はアプリまたはフォルダを取り除きます。以前の[チャット通知プラグイン](docs/plugin.md)はインストーラーと別に動作します。通知が重複する場合は無効にしてください。

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

テストには模擬データを使います。Python テストだけなら `python3 -m unittest discover -s tests -v` を実行します。指紋テスト一式には Node.js 22 以上が必要です。[判定処理](mac/Assessment.swift)と [Windows 版](windows/monitor.py)も参照してください。

## 🤝 謝辞

指紋データと採点処理は [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) から提供され、[元のライセンス](vendor/ModelTrace/LICENSE)と[出典](vendor/ModelTrace/provenance.json)を同梱しています。サンプル採取は [Dubias](https://github.com/Ikaleio/dubias) を参考にしました。Codex Pulse は独立したプロジェクトです。

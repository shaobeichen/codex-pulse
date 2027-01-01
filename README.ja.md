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

**Codex の回答品質が落ちた？** Codex Pulse はモデル名の横にアイコンを表示し、指示の見落としを知らせます。カーソルを合わせると理由がわかり、クリックすると詳細を確認できます。数字を使ったモデル指紋の検査も選べます。通常の監視は端末内で完結し、**追加のモデルリクエストは発生しません**。

<p align="center">⭐ Star で応援してもらえると嬉しいです &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star を贈る</a></p>

## 画面イメージ

<p align="center"><img src="docs/pulse-ja.png" width="354" alt="Codex の回答品質チェックの模擬例。推論テストは 4 問中 2 問正解で、モデル指紋の最有力候補は 91.5%"></p>

画像は模擬例です。🟢 劣化の兆候なし · 🟡 要確認 · 🔴 品質低下の疑いが強い

<a id="download"></a>

## インストール方法

**Codex からのインストールがおすすめです。** 次のリンクをコピーし、デスクトップ版の「マーケットプレイスを追加」に貼り付けます。Mac と Windows で共通です。

```text
https://github.com/shaobeichen/codex-pulse.git
```

[図解を見る](#installer)　·　[Mac 版または Windows 版を直接ダウンロード](#standalone)

<a id="installer"></a>

## Codex からインストール（おすすめ）

### 1–2　Pulse マーケットプレイスを追加

1. ChatGPT デスクトップアプリで Codex を開き、サイドバーの **プラグイン** から右上の **追加 → マーケットプレイスを追加** を選びます。
2. 上のリンクを貼り付けて追加します。すでに **Pulse** がある場合は、マーケットプレイスを更新してください。

![マーケットプレイスの追加画面に Codex Pulse のリンクを貼り付ける操作例](docs/marketplace-ja.svg)

### 3–4　インストーラーを追加して実行

3. **Pulse** マーケットプレイスで **Codex Pulse Installer** を検索し、**インストール** をクリックします。末尾に **Installer** が付くものを選んでください。旧版の Codex Pulse はテキスト通知用です。
4. **新しいチャット** を開き、入力欄に [`@`](https://learn.chatgpt.com/docs/plugins) を入力します。**Install Codex Pulse** スキルを選び、「このパソコンに Codex Pulse をインストールして」と送ります。ダウンロードとインストールを承認し、Windows ではセットアップ画面の案内に従います。

![Codex Pulse Installer を追加し、新しいチャットで Install Codex Pulse を選ぶ操作例](docs/installer-ja.svg)

**アイコンが表示されたら完了です。** ローカルの Codex チャットで、入力欄右下のモデル名の左にアイコンが表示されます。Mac ではメニューバーにも白いアイコンが表示されます。入力欄のアイコンはドラッグで移動できます。通常の監視にアクセシビリティの許可は不要です。

> プラグインを追加するとスキルが使えるようになります。一度実行すればアプリは単独で動くので、インストーラーを無効にできます。スキルが見つからない場合はプラグインを更新し、新しいチャットを開いてください。

<a id="standalone"></a>

## 直接ダウンロードしてインストール

「マーケットプレイスを追加」が見つからない場合は、同じアプリを直接インストールできます。どちらか一つの方法で十分です。開発ツールは不要です。

| 対応環境 | ダウンロード | 手順 |
| --- | --- | --- |
| macOS 13 以降 · Apple シリコン / Intel | [**DMG をダウンロード**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | DMG を開き、**Codex Pulse** を **Applications（アプリケーション）** にドラッグし、そこから起動します。 |
| Windows 10 / 11 · x64 プレビュー版 | [**EXE をダウンロード**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | **Codex-Pulse-Setup.exe** をダブルクリックして案内に従います。次回からスタートメニューで起動できます。 |

#### Mac のみ · Apple がアプリを検証できないと表示された場合

Mac 版は Apple の公証を受けていません。DMG にも[初回起動の手順](mac/First-Open.txt)が入っています。

1. 「アプリケーション」から **Codex Pulse** を開き、検証できないという警告を閉じます。
2. [公式リリース](https://github.com/shaobeichen/codex-pulse/releases)から入手し、配布元を信頼できる場合に限り、** → システム設定 → プライバシーとセキュリティ** で **セキュリティ** までスクロールします。
3. **Codex Pulse** の **このまま開く** を選択して確認します。表示がなければアプリをもう一度開いてから確認してください。

システム全体の設定は変更しないでください。破損やマルウェアの警告が出た場合は中止してください。[Apple 公式ガイド](https://support.apple.com/ja-jp/102445)

Windows 版は未署名のため、起動時に警告が表示される場合があります。

## 補足情報

両方の OS で Codex のローカル会話ログが必要です。既定ではシステムの言語に合わせます。日本語・簡体字中国語・英語に対応し、それ以外の場合は英語で表示します。

### Mac のメニューバー

白いアイコンをクリックすると検査結果が表示されます。右クリックで **ログイン時に開く**（既定でオン）を切り替えたり、[設定](docs/settings-ja.png) を開いたりできます。**Codex Pulse を終了** してもログイン時の設定は変わりません。

表示言語を切り替えるとパネルと案内がすぐに更新されます。通知やアイコンの表示設定、位置のリセットも可能です。[アクセシビリティの許可](docs/guide-ja.png) が必要なのは自動配置だけです。権限の変更を検出し、必要な場合のみ Pulse が再起動します。ドラッグでの移動には許可は不要です。

### ✨ Codex Pulse で何がわかる？

| 表示 | 検出したこと | 次に試すこと |
| --- | --- | --- |
| 🟢 劣化の兆候なし | 品質に関する警告なし、または推論テストで全問正解 | 通常どおり使い、重要な回答は個別に確認 |
| 🟡 品質低下の可能性 | 指示の見落としが 1 回、空の回答、別の質問に同じ長文で回答、またはテストで 1 問不正解 | 見落とした条件だけを改めて指定 |
| 🔴 品質低下の疑いが強い | 今回を含め、直近の検証可能な回答 5 件で 2 回以上の指示違反、またはテストで 2 問以上不正解 | 同じ設定で新しい会話を開き、同程度の問題を比較 |
| ⚪ 待機中・一時停止中 | 回答待ち、リクエストの中断、監視の一時停止 | 会話とログを確認 |

Codex の回答品質低下の検出にはローカルで確認できる情報を使います。長い会話、コンテキスト圧縮、モデル変更、指紋の不一致だけで赤にはなりません。緑は検査範囲内で問題が見つからなかったことを示します。すべての回答の正しさやサーバー内部の経路、計算資源の割り当てまでは確認できません。

**一致度が 91.5% なのに、なぜ赤いの？** この模擬例では、数字の並びは選択したモデルに似ています。一方、推論テストでは 4 問のうち 2 問を間違えました。モデルの特徴が似ていても、正しい答えが返るとは限りません。

### ⚡ 今すぐ検査

モデル指紋の下の **今すぐ検査 · 1 回** をクリックすると、ログイン済みの Codex CLI で独立した検査を 1 回実行します。1 回分の利用枠を使い、現在の会話は送信せず、自動再試行もしません。ローカルの候補の中で最も近いモデルと相対的な重みだけを表示します。単発の結果は参考値です。

Mac の[その他の機能](docs/options-ja.png)には、4 問の推論テスト（1 回分）と独立指紋テスト（3 回分）があります。実行前に確認が入ります。通常の監視は利用枠を消費しません。

### 💬 よくある質問

**91.5% はモデルが切り替わった確率ですか？** この数値はローカルの ModelTrace データに含まれる 23 候補の中で、首位のモデルが占める相対的な重みです。実際のモデルが候補に含まれない場合もあります。数値が高くても「判定保留」は証拠不足を意味します。採取方法は [Dubias](https://lm.ikale.io/) を参考にしており、ローカルでの採点結果はサイトと異なることがあります。

**別の会話の結果が出るのはなぜ？** 最後に書き込まれたローカルのメインセッションを追跡します。CLI を並行して使っている場合は **その他の機能** でセッション ID の末尾 6 文字を確認してください。通常の ChatGPT ウェブ版は対象外です。位置がずれた場合はドラッグで調整します。

**すぐに試すには？** 「JSON 配列だけを返してください。果物を 3 つ挙げてください。」と送ります。説明文やオブジェクトが返ると形式の警告が出ます。形式が正しくても中身が間違っている場合はあります。

<details>
<summary>検査の仕組み、利用枠、プライバシー</summary>

- 通常は `$CODEX_HOME/sessions`（既定は `~/.codex/sessions`）の会話やコマンドを含むログをメモリ上で解析します。ログの欠損、形式変更、並行作業で誤検知や見落としが起こり得ます。会話やキーを Dubias に送りません。
- 手動検査にはログイン済みの Codex CLI（Windows は codex.exe）が必要です。単発検査はライブラリ内の OpenAI GPT モデルに対応します。読み取り専用の一時作業環境を使用し、ユーザー設定を読み込みません。独自の接続経路とは異なる場合があり、過去の回答のモデルは特定できません。
- Windows の結果はメモリ内に保持します。Mac は表示・通知設定に加え、セッション識別子、設定、時刻、誤答番号や指紋結果を含む要約を最大 12 件保存します。同じ会話・設定の直近 30 分以内の結果だけを使用します。

</details>

### 🛠 更新と開発

更新時は Pulse を終了し、Mac では元の場所でアプリを置き換え、Windows ではインストーラーを再実行します。Mac はメニューバーから Codex Pulse を終了し、アプリをゴミ箱に移すと削除できます。Windows は「設定 → アプリ」から削除します。以前の[チャット通知プラグイン](docs/plugin.md)を無効にすると通知の重複を防げます。

<details>
<summary>ソースからのビルドとテスト</summary>

```sh
sh mac/build.sh
sh mac/test.sh
"build/Codex Pulse.app/Contents/MacOS/CodexPulse" --status
```

テストには模擬データを使います。Python テストだけなら `python3 -m unittest discover -s tests -v` を実行します。指紋テスト一式には Node.js 22 以上が必要です。[判定処理](mac/Assessment.swift)と [Windows 版](windows/monitor.py)も参照してください。

</details>

### 🤝 謝辞

指紋データと採点処理は [ModelTrace](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) から提供され、[元のライセンス](vendor/ModelTrace/LICENSE)と[出典](vendor/ModelTrace/provenance.json)を同梱しています。サンプル採取は [Dubias](https://github.com/Ikaleio/dubias) を参考にしました。Codex Pulse は独立したプロジェクトです。

### ライセンス

Codex Pulse 独自のコードには [GNU GPL v2.0 only](LICENSE) を適用します。第三者のコンポーネントはそれぞれのライセンスに従います。[NOTICE](NOTICE) と[対応するソースコードおよびビルドスクリプト](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip)をご覧ください。

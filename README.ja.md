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

**Codex の回答品質が落ちた？** Codex Pulse はローカルの会話を確認し、指示の見落としをモデル名の横にあるアイコンで知らせます。カーソルを合わせると理由が、クリックすると詳細が表示されます。通常の監視で追加のリクエストは発生しません。モデル指紋は「今すぐ検査」で確認できます。

<p align="center">⭐ Star で応援してもらえると嬉しいです &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star を贈る</a></p>

## 画面イメージ

<p align="center"><img src="docs/pulse-ja.png" width="354" alt="Codex Pulse の表示例。推論テストは 4 問中 2 問正解で、モデル指紋は一致"></p>

🟢 異常の兆候なし　🟡 要確認　🔴 品質低下の疑い　·　[詳細パネル](docs/options-ja.png)

画像はシミュレーションです。4 問中 2 問しか正解できず、赤い警告が出ています。指紋は数列の特徴を比較するため、回答に誤りがあっても選択したモデルと一致することがあります。

<a id="download"></a>

## インストール方法

**Codex からのインストールがおすすめです。** 次のリンクをコピーし、デスクトップ版の「マーケットプレイスを追加」に貼り付けます。Mac と Windows で共通です。

```text
https://github.com/shaobeichen/codex-pulse.git
```

[図解を見る](#installer)　·　[Mac 版または Windows 版を直接ダウンロード](#standalone)

<a id="installer"></a>

### Codex からインストール

#### 1–2　Pulse マーケットプレイスを追加

1. ChatGPT デスクトップアプリで Codex を開き、サイドバーの **プラグイン** から右上の **追加 → マーケットプレイスを追加** を選びます。
2. 上のリンクを貼り付けて追加します。すでに **Pulse** がある場合は、マーケットプレイスを更新してください。

![マーケットプレイスの追加画面に Codex Pulse のリンクを貼り付ける操作例](docs/marketplace-ja.svg)

#### 3–4　インストーラーを追加して実行

3. **Pulse** マーケットプレイスで **Codex Pulse Installer** を検索し、**インストール** をクリックします。
4. **新しいチャット** を開き、入力欄に `@` を入力します。**Install Codex Pulse** スキルを選び、「このパソコンに Codex Pulse をインストールして」と送ります。ダウンロードとインストールを承認し、Windows ではセットアップ画面の案内に従います。

![Codex Pulse Installer を追加し、新しいチャットで Install Codex Pulse を選ぶ操作例](docs/installer-ja.svg)

**アイコンが表示されたら完了です。** ローカルの Codex チャットで、入力欄右下のモデル名の左にアイコンが表示されます。Mac ではメニューバーにも白いアイコンが表示されます。入力欄のアイコンはドラッグで移動できます。通常の監視にアクセシビリティの許可は不要です。

> 手順 4 でスキルを実行するとデスクトップアプリがインストールされます。スキルが見つからない場合は、プラグインを更新して別のチャットを開いてください。

<a id="standalone"></a>

### 直接ダウンロードしてインストール

「マーケットプレイスを追加」が見つからない場合は、同じアプリを直接インストールできます。どちらか一つの方法で十分です。開発ツールは不要です。

| 対応環境 | ダウンロード | 手順 |
| --- | --- | --- |
| macOS 13 以降 · Apple シリコン / Intel | [**DMG をダウンロード**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse.dmg) | DMG を開き、**Codex Pulse** を **Applications（アプリケーション）** にドラッグし、そこから起動します。 |
| Windows 10 / 11 · x64 プレビュー版 | [**EXE をダウンロード**](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Setup.exe) | **Codex-Pulse-Setup.exe** をダブルクリックして案内に従います。次回からスタートメニューで起動できます。 |

Windows 版は未署名のため、起動時に警告が表示される場合があります。

#### Mac のみ · Apple がアプリを検証できないと表示された場合

Mac 版は Apple の公証を受けていません。DMG にも[初回起動の手順](mac/First-Open.txt)が入っています。

1. 「アプリケーション」から **Codex Pulse** を開き、検証できないという警告を閉じます。
2. [公式リリース](https://github.com/shaobeichen/codex-pulse/releases)から入手し、配布元を信頼できる場合に限り、** → システム設定 → プライバシーとセキュリティ** で **セキュリティ** までスクロールします。
3. **Codex Pulse** の **このまま開く** を選択して確認します。表示がなければアプリをもう一度開いてから確認してください。

## モデル指紋の見方

**今すぐ検査 · 1 回** を押すと、ログイン中の Codex CLI に独立したセッションで数列の生成を 1 回依頼します。同じ数列を端末上で [ModelTrace Guard](https://github.com/xqy2006/ModelTrace/tree/9dfc8ae9e6a162b5a7f27e088bf7db7e2ecca6ab/codex-plugin/modeltrace-guard) と [Dubias](https://github.com/Ikaleio/dubias/tree/a83878c97a1f4a99168e02ad1b4f760ea99dde1e) に渡します。会話履歴の送信や自動再試行は行いません。

| 表示 | 意味 |
| --- | --- |
| 単発・一致 | 両方の 1 位が選択中のモデルで、Guard の一致条件も満たしています。 |
| 単発・差異 | 両方が同じ別のモデルを 1 位とし、Guard の差異条件も満たしています。再確認をおすすめします。 |
| 根拠不足、順位の不一致、異常な標本 | 判断を保留し、パーセント表示を隠します。参照データと完全に重複する数列も判定に使いません。 |

**76.9% は何を示すの？** 画面例で ModelTrace Guard が最上位の候補に付けた重みです。Dubias は標本が 1 件の場合、順位だけを返します。この数値からモデルのすり替えや性能劣化の確率はわかりません。[判定条件とオフライン検証](docs/fingerprint.md) · [Dubias 公式サイト](https://lm.ikale.io/)

## 使い方と注意点

- **対象の会話**　ローカルに最後に書き込まれた Codex のメインセッションを監視します。複数の作業を並行する場合は詳細パネルでセッション ID を確認してください。ブラウザー版 ChatGPT は対象外です。
- **利用枠とプライバシー**　通常の監視では端末内の `$CODEX_HOME/sessions`（既定は `~/.codex/sessions`）を読みます。会話や鍵を指紋プロジェクトへ送信しません。単発検査は参照データに含まれる OpenAI の GPT モデルに対応します。独立した CLI リクエストはユーザー設定を読み込まないため、独自プロキシと経路が異なることがあります。過去の回答を生成したモデルの特定はできません。
- **Mac のメニューバー**　右クリックでログイン時の起動、[設定](docs/settings-ja.png)、終了を選べます。アイコンはドラッグで移動でき、自動配置だけに[アクセシビリティの許可](docs/guide-ja.png)が必要です。詳細パネルから推論テスト（1 回）と ModelTrace の 3 標本検査（3 回）も実行できます。
- **表示言語**　システムに合わせて日本語、簡体字中国語、英語を表示します。その他の言語では英語になります。

[ソースとビルド手順](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [第三者の権利表示](NOTICE)

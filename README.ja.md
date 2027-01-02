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

**Codex の回答品質が落ちた？** Codex Pulse はローカルの会話を確認し、指示の見落としをモデル名の横にあるアイコンで知らせます。カーソルを合わせると理由が、クリックすると詳細が表示されます。通常の監視で追加のリクエストは発生しません。モデル指紋は「今すぐ検査」で確認できます。

<p align="center">⭐ Star で応援してもらえると嬉しいです &nbsp;·&nbsp; <a href="https://github.com/shaobeichen/codex-pulse">Star を贈る</a></p>

<p align="center"><a href="https://shaobeichen.github.io/codex-pulse/ja/#check">Codex の回答品質が落ちたときの確認手順とモデル変更の調べ方</a> · <a href="https://shaobeichen.github.io/codex-pulse/ja/#test">同じ問題で回答の劣化をチェック</a></p>

## 画面イメージ

<p align="center"><img src="docs/pulse-ja.png" width="354" alt="Codex Pulse の表示例。品質の警告はなく、モデル指紋は選択と一致"></p>

🟢 異常の兆候なし　🟡 要確認　🔴 品質低下の疑い　·　[詳細パネル](docs/options-ja.png)

画面は表示例です。上の色はローカルの回答品質チェックを示し、下の指紋は生成した数列がどのモデルに最も近いかを示します。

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
4. **新しいチャット** を開き、入力欄に `@` を入力します。**Install Codex Pulse** スキルを選び、「このパソコンに Codex Pulse をインストールして」と送ります。ダウンロードとインストールを承認し、Windows では最初に「日本語」を選び、セットアップを完了します。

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

**Windows の言語選択**　対応する言語がある場合は Windows の表示言語が初期選択されます。最初の画面で「日本語」を選択してください。言語を変更するには、Pulse を終了して上の EXE を再実行します。アンインストールは不要です。

Windows 版は未署名のため、起動時に警告が表示される場合があります。

#### Mac のみ · Apple がアプリを検証できないと表示された場合

Mac 版は Apple の公証を受けていません。DMG にも[初回起動の手順](mac/First-Open.txt)が入っています。

1. 「アプリケーション」から **Codex Pulse** を開き、検証できないという警告を閉じます。
2. [公式リリース](https://github.com/shaobeichen/codex-pulse/releases)から入手し、配布元を信頼できる場合に限り、** → システム設定 → プライバシーとセキュリティ** で **セキュリティ** までスクロールします。
3. **Codex Pulse** の **このまま開く** を選択して確認します。表示がなければアプリをもう一度開いてから確認してください。

## モデル指紋の見方

**今すぐ検査** を押すと最有力候補と判定が表示されます。ログイン中の Codex CLI で独立したリクエストを 3 回実行し、利用枠を消費します。会話履歴は送りません。通常の監視中は自動で検査しません。

| 表示 | 意味 |
| --- | --- |
| 選択と一致 | 両方の 1 位が選択中のモデルで、判定に必要な根拠もあります。 |
| 不一致の疑い | 両方が同じ別のモデルを示しています。再確認をおすすめします。 |
| 最有力候補 / 判定に差あり | 根拠が弱い場合や 1 位が異なる場合は、参考として候補を表示します。 |
| 標本が無効、異常、重複 | 信頼できる結果を得られず、候補を表示しません。 |

例の **94.1%** は Dubias の参照モデル内での 1 位の相対的な重みです。ModelTrace Guard で照合します。この数値から性能低下やモデルのすり替えの確率はわかりません。[判定方法とオフライン検証](docs/fingerprint.md)

## 使い方と注意点

- **対象の会話**　ローカルに最後に書き込まれた Codex のメインセッションを監視します。並行作業中は表示対象が切り替わる場合があります。ブラウザー版 ChatGPT は対象外です。
- **利用枠とプライバシー**　通常の監視では端末内の `$CODEX_HOME/sessions`（既定は `~/.codex/sessions`）を読みます。会話や鍵を指紋プロジェクトへ送信しません。単発検査は参照データに含まれる OpenAI の GPT モデルに対応します。独立した CLI リクエストはユーザー設定を読み込まないため、独自プロキシと経路が異なることがあります。過去の回答を生成したモデルの特定はできません。
- **操作**　「その他の機能」で監視を一時停止したりアイコンを非表示にしたりできます。Mac ではメニューバーを右クリックしてログイン時の起動、[設定](docs/settings-ja.png)、終了を選べます。アイコンはドラッグで移動でき、自動配置だけに[アクセシビリティの許可](docs/guide-ja.png)が必要です。
- **表示言語**　初期設定ではシステムに合わせて日本語、簡体字中国語、英語を表示します。その他の言語では英語になります。

[ソースとビルド手順](https://github.com/shaobeichen/codex-pulse/releases/latest/download/Codex-Pulse-Source.zip) · [GPL-2.0-only](LICENSE) · [第三者の権利表示](NOTICE)

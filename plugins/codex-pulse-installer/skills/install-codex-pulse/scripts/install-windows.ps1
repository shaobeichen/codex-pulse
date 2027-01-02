param(
    [switch]$CheckOnly,
    [string]$UICulture = [System.Globalization.CultureInfo]::CurrentUICulture.Name
)
$ErrorActionPreference = 'Stop'
$url = 'https://github.com/shaobeichen/codex-pulse/releases/download/v0.7.8/Codex-Pulse-Setup.exe'
$expected = '5d61ecb12c167a1ee2a019937465aa8fb07697a8c3e5d6c28a45a38fb9ef47b8'

# Keep UTF-8 BOM for Windows PowerShell 5.1 on non-English Windows.
$language = switch -Regex ($UICulture) {
    '^zh([-_]|$)' { 'zh' }
    '^ja([-_]|$)' { 'ja' }
    default { 'en' }
}
$messages = @{
    en = @{
        unsupported = '64-bit Windows is required.'
        present = 'Codex Pulse is already installed. No changes were made.'
        downloading = 'Downloading Codex Pulse from GitHub...'
        failed = 'Download failed. Check your connection to GitHub.'
        checksum = 'Unexpected installer checksum. Nothing installed.'
        verified = 'SHA256 verified'
        wizard = 'Select a language in Setup and finish installing Codex Pulse.'
        cancelled = 'Installation cancelled or incomplete.'
        installed = 'Installed to'
    }
    zh = @{
        unsupported = '需要 64 位 Windows 系统。'
        present = '已安装 Codex Pulse，未做更改。'
        downloading = '正在从 GitHub 下载 Codex Pulse…'
        failed = '下载失败，请检查能否连接 GitHub。'
        checksum = '安装包校验失败，已停止安装。'
        verified = 'SHA256 校验通过'
        wizard = '请在安装向导中选择「简体中文」，按提示完成安装。'
        cancelled = '安装已取消或未完成。'
        installed = '已安装至'
    }
    ja = @{
        unsupported = '64 ビット版の Windows が必要です。'
        present = 'Codex Pulse はすでにインストールされています。変更はありません。'
        downloading = 'GitHub から Codex Pulse をダウンロードしています…'
        failed = 'ダウンロードできませんでした。GitHub への接続を確認してください。'
        checksum = '検証に失敗したため、インストールを中止しました。'
        verified = 'SHA256 検証済み'
        wizard = 'セットアップで「日本語」を選択し、画面の案内に従ってください。'
        cancelled = 'インストールがキャンセルされたか、完了していません。'
        installed = 'インストール先'
    }
}
$msg = $messages[$language]
if (![Environment]::Is64BitOperatingSystem) { throw $msg.unsupported }
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Codex Pulse'
$exe = Join-Path $dest 'Codex Pulse.exe'
if (!$CheckOnly -and (Test-Path -LiteralPath $exe -PathType Leaf)) {
    Write-Output "$($msg.present) $dest"
    return
}
$work = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
try {
    $setup = Join-Path $work.FullName 'Codex-Pulse-Setup.exe'
    Write-Output $msg.downloading
    $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
    if (Test-Path -LiteralPath $curl) {
        & $curl --proto '=https' --proto-redir '=https' -fsSL --retry 2 --max-time 240 -o $setup $url
        if ($LASTEXITCODE) { throw "$($msg.failed) (curl $LASTEXITCODE)" }
    } else {
        # Windows PowerShell 5 redraws the progress bar for every chunk.
        $ProgressPreference = 'SilentlyContinue'
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $setup -TimeoutSec 240 }
        catch { throw $msg.failed }
    }
    if ((Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash -ne $expected) {
        throw $msg.checksum
    }
    if ($CheckOnly) { Write-Output $msg.verified; return }
    Write-Output $msg.wizard
    # Wait only for Setup, not for Pulse launched by the finish page.
    $process = Start-Process -FilePath $setup -PassThru
    $process.WaitForExit()
    if ($process.ExitCode -or !(Test-Path -LiteralPath $exe -PathType Leaf)) {
        throw $msg.cancelled
    }
    Write-Output "$($msg.installed) $dest"
} finally {
    Remove-Item -LiteralPath $work.FullName -Recurse -Force
}

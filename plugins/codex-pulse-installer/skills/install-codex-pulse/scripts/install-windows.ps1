param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$url = 'https://github.com/shaobeichen/codex-pulse/releases/download/v0.7.2/Codex-Pulse-Setup.exe'
$expected = '1537929048118927d6f0aeaaf8054f5f7832ffee034b01c90147f996b6196ecd'
if (![Environment]::Is64BitOperatingSystem) { throw '64-bit Windows is required' }
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Codex Pulse'
if (!$CheckOnly -and (Test-Path -LiteralPath $dest)) { throw "Already present, nothing changed: $dest" }
$work = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
try {
    $setup = Join-Path $work.FullName 'Codex-Pulse-Setup.exe'
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $setup -TimeoutSec 240
    if ((Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash -ne $expected) {
        throw 'Unexpected installer checksum. Nothing installed.'
    }
    if ($CheckOnly) { Write-Output 'SHA256 verified'; return }
    $process = Start-Process $setup -PassThru -Wait
    if ($process.ExitCode -or !(Test-Path -LiteralPath "$dest\Codex Pulse.exe")) {
        throw 'Installation cancelled or incomplete.'
    }
    Write-Output "Installed: $dest"
} finally {
    Remove-Item -LiteralPath $work.FullName -Recurse -Force
}

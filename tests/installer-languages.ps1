# UTF-8 BOM is required for non-ASCII assertions on Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot '../plugins/codex-pulse-installer/skills/install-codex-pulse/scripts/install-windows.ps1'
$original = $env:LOCALAPPDATA
$temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
try {
    $env:LOCALAPPDATA = $temp
    $folder = New-Item -ItemType Directory -Path "$temp/Programs/Codex Pulse" -Force
    New-Item -ItemType File -Path "$folder/Codex Pulse.exe" | Out-Null
    function Get-UICulture { return $script:mockCulture }
    $checks = @{ 'zh-CN' = '已安装'; 'zh-TW' = '已安装'; 'ja-JP' = 'すでに'; 'en-US' = 'already installed'; 'fr-FR' = 'already installed' }
    foreach ($name in $checks.Keys) {
        $script:mockCulture = [System.Globalization.CultureInfo]::GetCultureInfo($name)
        $message = (& $installer) -join ' '
        Write-Host "$name -> $message"
        if (!$message.Contains($checks[$name])) { throw "Wrong message for $name. Expected $($checks[$name]), got $message" }
    }
} finally {
    $env:LOCALAPPDATA = $original
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}

# Only accept a window handle and a known template. No arbitrary script or text.
param([Parameter(Mandatory=$true)][long]$Handle,
      [Parameter(Mandatory=$true)][ValidateSet(0,307,319,331)][int]$Size,
      [ValidateSet('zh','en','ja')][string]$Language='zh')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase, System.Windows.Forms
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class PulseWindow {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr w);
}
'@
$templates = Get-Content -LiteralPath "$PSScriptRoot/../shared/prompts.json" -Encoding UTF8 -Raw | ConvertFrom-Json
if ($Language -ne 'zh') { $templates = $templates.$Language }
$text = if ($Size) { $templates.numbers.Replace('{n}', [string]$Size) } else { $templates.pelican }
$hw = [IntPtr]$Handle
$ui = [System.Windows.Automation.AutomationElement]
$win = $ui::FromHandle($hw)
$pidTarget = $win.Current.ProcessId
if ((Get-Process -Id $pidTarget).ProcessName -notin @('Codex','ChatGPT')) { exit 2 }
if ([PulseWindow]::GetForegroundWindow() -ne $hw) { exit 3 }
$box = $win.Current.BoundingRectangle
function Test-Composer($Item) {
    if (!$Item) { return $false }
    $c = $Item.Current
    $r = $c.BoundingRectangle
    if ($c.ProcessId -ne $pidTarget -or $c.IsPassword -or $c.IsOffscreen -or !$c.IsEnabled -or !$c.IsKeyboardFocusable) { return $false }
    if ($c.ControlType -ne [System.Windows.Automation.ControlType]::Edit -and $c.ControlType -ne [System.Windows.Automation.ControlType]::Document) { return $false }
    if ($r.Width -lt 160 -or $r.Height -lt 12 -or $r.Height -gt $box.Height*0.6 -or $r.Bottom -lt $box.Bottom-220 -or $r.Right -lt $box.Left+$box.Width*0.5) { return $false }
    $label = "$($c.Name) $($c.AutomationId) $($c.HelpText)"
    if ($label -match 'search|terminal|password|find|搜|终端|查找|密码|検索|ターミナル|パスワード') { return $false }
    $pattern = $null
    if ($Item.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern,[ref]$pattern) -and $pattern.Current.IsReadOnly) { return $false }
    return $c.ControlType -eq [System.Windows.Automation.ControlType]::Edit -or $label -match 'prompt|message|ask|codex|输入|提问|消息|質問|メッセージ|入力'
}
$field = $ui::FocusedElement
if (!(Test-Composer $field)) {
    $field = $null
    foreach ($offset in @(80,110,145,180)) {
        $point = [System.Windows.Point]::new($box.Left+$box.Width*0.6,$box.Bottom-$offset)
        $item = $ui::FromPoint($point)
        for ($i=0; $i -lt 5 -and $item; $i++) {
            if (Test-Composer $item) { $field=$item; break }
            $item = [System.Windows.Automation.TreeWalker]::ControlViewWalker.GetParent($item)
        }
        if ($field) { break }
    }
}
if (!$field -or [PulseWindow]::GetForegroundWindow() -ne $hw) { exit 4 }
$field.SetFocus()
Start-Sleep -Milliseconds 90
function Test-Target {
    return ([PulseWindow]::GetForegroundWindow() -eq $hw -and $field.Current.HasKeyboardFocus -and (Test-Composer $field))
}
if (!(Test-Target)) { exit 5 }
[System.Windows.Forms.SendKeys]::SendWait('^{END}')
if (!(Test-Target)) { exit 6 }
[System.Windows.Forms.Clipboard]::SetText($text)
if (!(Test-Target) -or [System.Windows.Forms.Clipboard]::GetText() -cne $text) { exit 7 }
[System.Windows.Forms.SendKeys]::SendWait('^v')

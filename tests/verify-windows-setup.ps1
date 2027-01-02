# Run only on the disposable Windows release runner.
$ErrorActionPreference = 'Stop'
$exe = Join-Path $env:LOCALAPPDATA 'Programs/Codex Pulse/Codex Pulse.exe'
$locales = [ordered]@{ chinesesimplified = 'zh'; japanese = 'ja'; english = 'en' }
foreach ($lang in $locales.Keys) {
    Write-Host "Installing with /LANG=$lang"
    $log = Join-Path $env:RUNNER_TEMP "pulse-setup-$lang.log"
    $setup = Start-Process 'build/Codex-Pulse-Setup.exe' -ArgumentList '/VERYSILENT','/NORESTART','/SUPPRESSMSGBOXES',"/LANG=$lang","/LOG=`"$log`"" -PassThru
    if (!$setup.WaitForExit(90000) -or $setup.ExitCode) {
        if (Test-Path $log) { Get-Content $log -Tail 18 }
        throw "Setup failed or timed out for $lang. Exit code $($setup.ExitCode)"
    }
    $choice = Get-ItemPropertyValue -LiteralPath 'HKCU:\Software\shaobeichen\Codex Pulse' -Name Language
    Write-Host "Setup saved $choice. Launching Pulse in $($locales[$lang])"
    if ($choice -ne 'auto' -and $choice -ne $locales[$lang]) { throw "Setup saved the wrong language" }
    $env:PULSE_SMOKE_EXPECT_LANGUAGE = $locales[$lang]
    $test = Start-Process $exe -ArgumentList '--smoke' -PassThru
    if (!$test.WaitForExit(60000)) {
        $test.Refresh()
        throw "Pulse smoke test timed out for $lang. Window title $($test.MainWindowTitle)"
    }
    if ($test.ExitCode) {
        $failure = Join-Path $env:TEMP 'pulse-smoke-error.log'
        if (Test-Path $failure) { Get-Content $failure -Tail 18 }
        throw "Pulse failed for $lang with $($test.ExitCode)"
    }
    Write-Host "Verified $lang"
}

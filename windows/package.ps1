$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot/.."
$version = ([xml](Get-Content mac/Info.plist -Raw)).SelectSingleNode("//key[.='CFBundleShortVersionString']/following-sibling::string[1]").InnerText
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid version' }
$argsForBuild = @(
    '--noconfirm','--onedir','--windowed','--clean','--name','Codex Pulse',
    '--icon','plugins/codex-pulse/assets/pulse.png','--paths','plugins/codex-pulse',
    '--add-data','vendor/Dubias:vendor/Dubias',
    '--add-data','shared:shared','--add-data','vendor/ModelTrace:vendor/ModelTrace',
    '--add-data','plugins/codex-pulse/assets:plugins/codex-pulse/assets',
    '--add-data','windows/score.mjs:windows',
    '--specpath','.','windows/app.py'
)
python -m PyInstaller @argsForBuild
if ($LASTEXITCODE) { throw 'PyInstaller failed' }
$runtime = 'dist/Codex Pulse/_internal'
Copy-Item LICENSE,NOTICE 'dist/Codex Pulse/'
Copy-Item vendor/TclTk/Tcl-LICENSE,vendor/TclTk/Tk-LICENSE $runtime
$node = (Get-Command node.exe).Source
Copy-Item $node "$runtime/node.exe"
Copy-Item (Join-Path (Split-Path $node) 'LICENSE') "$runtime/node-LICENSE.txt"
Copy-Item (Join-Path (python -c 'import sys;print(sys.base_prefix)') 'LICENSE.txt') "$runtime/python-LICENSE.txt"
$iscc = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Inno Setup 6\ISCC.exe'
if (!(Test-Path $iscc)) { throw 'Install Inno Setup 6 to build the installer' }
& $iscc "/DPulseVersion=$version" windows/installer.iss
if ($LASTEXITCODE) { throw 'Inno Setup failed' }

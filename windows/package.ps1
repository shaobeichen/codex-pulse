$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot/.."
$version = ([xml](Get-Content mac/Info.plist -Raw)).SelectSingleNode("//key[.='CFBundleShortVersionString']/following-sibling::string[1]").InnerText
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid version' }
New-Item -ItemType Directory -Force -Path build | Out-Null
python -c "from PIL import Image; Image.open('plugins/codex-pulse/assets/pulse.png').save('build/pulse.ico', sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128)])"
if ($LASTEXITCODE) { throw 'Installer icon conversion failed' }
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
Copy-Item windows/languages/LICENSE.txt "$runtime/Inno-Setup-LICENSE.txt"
Copy-Item $node "$runtime/node.exe"
Copy-Item (Join-Path (Split-Path $node) 'LICENSE') "$runtime/node-LICENSE.txt"
Copy-Item (Join-Path (python -c 'import sys;print(sys.base_prefix)') 'LICENSE.txt') "$runtime/python-LICENSE.txt"
$iscc = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Inno Setup 6\ISCC.exe'
if (!(Test-Path $iscc)) { throw 'Install Inno Setup 6 to build the installer' }
& $iscc "/DPulseVersion=$version" windows/installer.iss
if ($LASTEXITCODE) { throw 'Inno Setup failed' }

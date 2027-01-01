[Setup]
AppId=io.github.shaobeichen.codexpulse
AppName=Codex Pulse
AppVersion={#PulseVersion}
AppPublisher=shaobeichen
AppPublisherURL=https://github.com/shaobeichen/codex-pulse
SourceDir=..
DefaultDirName={localappdata}\Programs\Codex Pulse
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
UninstallDisplayIcon={app}\Codex Pulse.exe
DisableProgramGroupPage=yes
DisableDirPage=yes
WizardStyle=modern
OutputDir=build
OutputBaseFilename=Codex-Pulse-Setup
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"

[Files]
Source: "dist\Codex Pulse\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{userprograms}\Codex Pulse"; Filename: "{app}\Codex Pulse.exe"

[Run]
Filename: "{app}\Codex Pulse.exe"; Description: "{cm:LaunchProgram,Codex Pulse}"; Flags: postinstall nowait skipifsilent

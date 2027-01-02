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
SetupIconFile=build\pulse.ico
LanguageDetectionMethod=uilanguage
ShowLanguageDialog=yes
UsePreviousLanguage=no
OutputDir=build
OutputBaseFilename=Codex-Pulse-Setup
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"

[Registry]
Root: HKCU; Subkey: "Software\shaobeichen\Codex Pulse"; ValueType: string; ValueName: "Language"; ValueData: "{code:AppLanguage}"; Flags: uninsdeletevalue uninsdeletekeyifempty

[Files]
Source: "dist\Codex Pulse\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{userprograms}\Codex Pulse"; Filename: "{app}\Codex Pulse.exe"

[Run]
Filename: "{app}\Codex Pulse.exe"; Description: "{cm:LaunchProgram,Codex Pulse}"; Flags: postinstall nowait skipifsilent

[Code]
// Follow Windows unless the user chose a different language in Setup.
function AppLanguage(Param: String): String;
var
  DefaultLanguage: String;
begin
  case (GetUILanguage and $3FF) of
    $04: DefaultLanguage := 'zh';
    $11: DefaultLanguage := 'ja';
  else
    DefaultLanguage := 'en';
  end;
  Result := 'en';
  if ActiveLanguage = 'chinesesimplified' then Result := 'zh';
  if ActiveLanguage = 'japanese' then Result := 'ja';
  if Result = DefaultLanguage then Result := 'auto';
end;

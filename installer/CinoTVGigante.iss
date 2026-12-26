#define AppName "CinoTV Gigante"
#define AppVersion "2.2.0"
#define AppPublisher "Cinosoft"
#define AppExeName "CinoTVGigante.exe"

[Setup]
AppId={{B86E495F-2199-4C5B-AE55-7D08081FDDB1}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\CinoTV Gigante
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
SetupIconFile=..\assets\cinotv-logo.ico
UninstallDisplayIcon={app}\{#AppExeName}
OutputDir=C:\Users\Cynosoft MZ\Desktop
OutputBaseFilename=CinoTVGigante-Setup-{#AppVersion}-Atualizado
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
WizardStyle=modern
Compression=lzma2/ultra64
SolidCompression=yes
VersionInfoVersion=2.2.0.0
VersionInfoProductName={#AppName}
VersionInfoCompany={#AppPublisher}

[Languages]
Name: "portuguese"; MessagesFile: "compiler:Languages\Portuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "Criar um atalho no Ambiente de Trabalho"; GroupDescription: "Atalhos:"

[Files]
Source: "..\dist\CinoTVGigante-Updated\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Iniciar CinoTV Gigante"; Flags: nowait postinstall skipifsilent

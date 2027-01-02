; The installer for Windows. For this login only, so nobody needs to be an administrator.
; ISCC /DVersion=1.2.3 /DFiles=<folder of the finished app> /DOut=<folder> setup.iss
#define Name "KJT Family Agenda"
#define Exe "KJTFamilyAgenda.exe"
#define Window "KJT Family Agenda"

[Setup]
; Never change this number: it tells Windows that a new version replaces the old one.
AppId={{6B0E3E0C-6F0B-4B62-9B0E-5D2C7C1F9A41}
AppName={#Name}
AppVersion={#Version}
AppVerName={#Name}
AppPublisher=Knowing Jesus Today
AppPublisherURL=https://knowingjesus.today/
VersionInfoVersion={#Version}
VersionInfoDescription={#Name}
DefaultDirName={autopf}\{#Name}
PrivilegesRequired=lowest
DisableWelcomePage=yes
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
CloseApplications=force
RestartApplications=no
SetupIconFile=app_icon.ico
UninstallDisplayIcon={app}\{#Exe}
UninstallDisplayName={#Name}
WizardStyle=modern
ShowLanguageDialog=no
Compression=lzma2/max
SolidCompression=yes
OutputDir={#Out}
OutputBaseFilename=kjt-family-agenda-windows-{#Version}

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
#if FileExists(CompilerPath + "Languages\Arabic.isl")
Name: "ar"; MessagesFile: "compiler:Languages\Arabic.isl"
#endif
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktop"; Description: "{cm:CreateDesktopIcon}"

[Files]
Source: "{#Files}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{autoprograms}\{#Name}"; Filename: "{app}\{#Exe}"
Name: "{autodesktop}\{#Name}"; Filename: "{app}\{#Exe}"; Tasks: desktop

[Run]
Filename: "{app}\{#Exe}"; Description: "{cm:LaunchProgram,{#Name}}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\{#Exe}"; Flags: nowait; Check: OpenAgain

[CustomMessages]
en.Family=Also delete the family's agenda from this computer? This cannot be undone.
es.Family=¿Borrar también la agenda de la familia de este ordenador? No se puede deshacer.
fr.Family=Supprimer aussi l’agenda de la famille de cet ordinateur ? C’est définitif.
#if FileExists(CompilerPath + "Languages\Arabic.isl")
ar.Family=هل تريد أيضًا حذف مفكرة العائلة من هذا الحاسوب؟ لا يمكن التراجع عن ذلك.
#endif

[Code]
{ The app itself asked for this new version and wants to be opened again. }
function OpenAgain: Boolean;
begin
  Result := ExpandConstant('{param:OPEN|0}') = '1';
end;

function InitializeUninstall: Boolean;
var
  W: HWND;
begin
  W := FindWindowByWindowName('{#Window}');
  if W <> 0 then begin
    PostMessage(W, 16, 0, 0);
    Sleep(3000);
  end;
  Result := True;
end;

procedure CurUninstallStepChanged(S: TUninstallStep);
begin
  if (S = usPostUninstall) and not UninstallSilent then
    if MsgBox(CustomMessage('Family'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then begin
      DelTree(ExpandConstant('{userappdata}\Knowing Jesus Today\{#Name}'), True, True, True);
      RemoveDir(ExpandConstant('{userappdata}\Knowing Jesus Today'));
    end;
end;

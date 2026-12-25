; Velopack owns the per-user application and its uninstaller.
[Setup]
AppId=Shifter.ProxyApp
AppName=Shifter Proxy App
AppVersion={#ReleaseVersion}
AppPublisher=Shifter
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename=Shifter-Setup-win-x64
SolidCompression=yes
Compression=lzma2
SignTool=Azure
CloseApplications=no
RestartApplications=no

[Files]
Source: "{#StageDir}\Shifter-Velopack-Setup.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "user-install.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Run]
Filename: "{localappdata}\Shifter.ProxyApp\Shifter.exe"; Description: "Launch Shifter"; Flags: nowait postinstall skipifsilent; Check: InstallationSucceeded

[Code]
var
  InstallationError: String;

function PowerShell(): String;
begin
  Result := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
end;

function InstallationSucceeded(): Boolean;
begin
  Result := InstallationError = '';
end;

// Exit codes come from user-install.ps1.
function FailureReason(const Code: Integer): String;
begin
  case Code of
    11: Result := 'Setup is running with administrator rights. Open it with a normal double-click. If User Account Control is turned off, turn it on, restart and try again, or use a standard Windows account.';
    12: Result := 'Shifter is still running. Quit it from the notification area, then run Setup again.';
    13: Result := 'The app package could not be installed. Security software may have blocked it. Check its log, then run Setup again.';
    14: Result := 'The app files are missing after installation. Security software may have removed them. Check its quarantine, then run Setup again.';
  else
    Result := 'Windows PowerShell could not complete the installation. Security software or a system policy may be blocking it.';
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ExitCode: Integer;
  Params: String;
begin
  if CurStep <> ssPostInstall then Exit;
  Params := ExpandConstant('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{tmp}\user-install.ps1" -Setup "{tmp}\Shifter-Velopack-Setup.exe"');
  if not Exec(PowerShell(), Params, '', SW_HIDE, ewWaitUntilTerminated, ExitCode) then
    InstallationError := 'Setup could not start Windows PowerShell. Security software or a system policy may be blocking it. (error ' + IntToStr(ExitCode) + ')'
  else if ExitCode <> 0 then
    InstallationError := FailureReason(ExitCode) + ' (code ' + IntToStr(ExitCode) + ')';
  if InstallationError <> '' then Log(InstallationError);
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if (CurPageID = wpFinished) and (InstallationError <> '') then begin
    WizardForm.FinishedHeadingLabel.Caption := 'Shifter setup needs repair';
    WizardForm.FinishedLabel.Caption := InstallationError;
  end;
end;

function GetCustomSetupExitCode(): Integer;
begin
  Result := 0;
  if InstallationError <> '' then Result := 10;
end;

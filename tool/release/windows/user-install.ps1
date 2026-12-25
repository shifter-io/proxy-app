param(
    [Parameter(Mandatory)][string] $Setup
)
$ErrorActionPreference = 'Stop'
# installer.iss turns these exit codes into messages. Any other error exits 1.
$principal = [Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 11 }
$currentSession = (Get-Process -Id $PID).SessionId
if (Get-Process shifter_app -ErrorAction SilentlyContinue | Where-Object SessionId -eq $currentSession) { exit 12 }

$result = Start-Process -FilePath $Setup -ArgumentList '--silent' -PassThru -Wait
if ($result.ExitCode -ne 0) { exit 13 }
$runner = Join-Path $env:LOCALAPPDATA 'Shifter.ProxyApp\current\shifter_app.exe'
if (-not (Test-Path -LiteralPath $runner -PathType Leaf)) { exit 14 }

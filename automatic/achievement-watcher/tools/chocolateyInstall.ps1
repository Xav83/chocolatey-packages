$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/xan105/Achievement-Watcher/releases/download/1.6.8/Achievement.Watcher.Setup.exe'
$checksum32  = 'e2a5d72e98bb5b4225d8925fd20e604330840473a7b6215a0a5f0b7363d0e1bf'

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'   # Inno Setup
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

# The project is archived: disable the app's own daily updater (scheduled task running
# 'nw.exe -config updater.json'). Updates come from Chocolatey. The Startup shortcut is kept: it
# starts the watchdog ('nw.exe -config watchdog.json'), which shows the achievement notifications.
Get-ScheduledTask -TaskName 'Achievement Watcher Upgrade Daily' -ErrorAction SilentlyContinue |
  Disable-ScheduledTask | Out-Null

$ErrorActionPreference = 'Stop'

$url64       = ''
$checksum64  = ''

$toolsDir   = Split-Path -Parent $MyInvocation.MyCommand.Definition
$installDir = Join-Path $toolsDir 'AntiDupl'
$exe        = Join-Path $installDir 'AntiDupl.NET.WinForms.exe'

# AntiDupl has no installer: the program is unpacked into the package folder.
$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = $installDir
}
Install-ChocolateyZipPackage @packageArgs

# A single 'antidupl' command that starts the GUI without waiting, instead of the automatic
# shim named after the executable.
Get-ChildItem $installDir -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -Type File -Force | Out-Null }
Install-BinFile -Name 'antidupl' -Path $exe -UseStart

Install-ChocolateyShortcut -ShortcutFilePath "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\AntiDupl.lnk" `
  -TargetPath $exe -WorkingDirectory $installDir

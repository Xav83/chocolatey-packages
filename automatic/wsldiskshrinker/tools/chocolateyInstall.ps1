$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/kxxt/WSLDiskShrinker/releases/download/v0.2.2/wsl-disk-shrinker-setup.exe'
$checksum64  = 'ba7e4b1fa78888da73e7f2f11f8e7cda290f65dd7990b90d87546168871d12f4'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'   # Inno Setup
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

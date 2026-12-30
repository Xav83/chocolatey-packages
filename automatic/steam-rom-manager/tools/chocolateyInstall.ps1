$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/SteamGridDB/steam-rom-manager/releases/download/v2.6.3/Steam-ROM-Manager-Setup-2.6.3.exe'
$checksum32  = '5a99520d436e1f9f358e9c6330249915907d22fd408250219ede7763a67d55e1'

# No ARM64 URL needed (#57): built with 'electron-builder --win --x64 --arm64' and no arch in its name,
# this is electron-builder's universal installer. It holds both builds and installs the native one
# (IsNativeARM64). The 'Steam-ROM-Manager-<v>-arm64.msi' is the same ARM64 build as an MSI.

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

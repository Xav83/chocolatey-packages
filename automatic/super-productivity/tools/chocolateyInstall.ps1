$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/super-productivity/super-productivity/releases/download/v20.4.0/Super-Productivity-Setup-x64.exe'
$checksum64  = '4529ebca3da3c184c0ac2d5154a10c0bf81dee017b75ccb53817694c5712ba9e'

# No ARM64 URL needed (#57): this is electron-builder's universal installer. It holds both the x64 and
# ARM64 builds and installs the native one (IsNativeARM64). 'Super-Productivity-Setup-arm64.exe' is
# the same file under another name (same checksum).

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

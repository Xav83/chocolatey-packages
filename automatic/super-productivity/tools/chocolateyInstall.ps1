$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/super-productivity/super-productivity/releases/download/v20.4.0/Super-Productivity-Setup-x64.exe'
$checksum64  = '4529ebca3da3c184c0ac2d5154a10c0bf81dee017b75ccb53817694c5712ba9e'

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

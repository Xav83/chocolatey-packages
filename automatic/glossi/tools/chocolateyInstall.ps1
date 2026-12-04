$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Alia5/GlosSI/releases/download/0.0.8.1/GlosSI-0.0.8.1.zip'
$checksum64  = '4f4fa3fe80c7481e0afba3150a9eb2d8e178dc8efe93b05b6631ee5c32d3bd37'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

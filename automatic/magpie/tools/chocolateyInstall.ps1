$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Blinue/Magpie/releases/download/v0.13.0/Magpie-v0.13.0-x64.zip'
$checksum64  = 'a3f774dce9d2e050fb0934c362d51d8db459a2e79e6f937bdb86852312899a9e'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

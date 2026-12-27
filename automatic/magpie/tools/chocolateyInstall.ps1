$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Blinue/Magpie/releases/download/v0.13.1/Magpie-v0.13.1-x64.zip'
$checksum64  = '8a23bbaff3283e18624f946dd1c6b408cef69f0ab4a42efaf215d816eb89f838'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

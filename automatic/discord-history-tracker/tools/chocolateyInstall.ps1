$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/chylex/Discord-History-Tracker/releases/download/v47.4/win-x64.zip'
$checksum64  = '26538e0453054f9919893f03b6c07197662f5d0b0d0e48a8eb078e77f3964bc0'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/chylex/Discord-History-Tracker/releases/download/v47.5/win-x64.zip'
$checksum64  = '3a45afb011cfecccca929c2e16cc8cf614d11b99d73bfedb28daac2dd9ce16d6'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

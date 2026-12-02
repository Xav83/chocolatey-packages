$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/TekkaGB/AemulusModManager/releases/download/6.6.0/AemulusPackageManagerv6.6.0.7z'
$checksum64  = '219a368e34d42797ee7afbf4398300156538a40f0e0e850242240d6aaee576b2'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

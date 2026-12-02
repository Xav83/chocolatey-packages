$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/ififfy/flipflip/releases/download/v3.2.2/FlipFlip-Windows-32bit.zip'
$checksum32  = 'a171b9a6038aeeb57fa6a1bb61c450de459b01c7e30d18d7d3f98a2933f508ab'
$url64       = 'https://github.com/ififfy/flipflip/releases/download/v3.2.2/FlipFlip-Windows.zip'
$checksum64  = 'af11c44ae44805b59f7472a694e64368cb5b27a0266aa16b691af81822eeef0f'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'ZIP'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

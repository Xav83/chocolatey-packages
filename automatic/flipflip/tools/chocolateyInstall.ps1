$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/ififfy/flipflip/releases/download/v3.2.2/FlipFlip-Windows.zip'
$checksum64  = 'af11c44ae44805b59f7472a694e64368cb5b27a0266aa16b691af81822eeef0f'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'ZIP'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

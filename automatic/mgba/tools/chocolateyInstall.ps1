$ErrorActionPreference = 'Stop'

$packageName = 'mgba'
$url32       = 'https://github.com/mgba-emu/mgba/releases/download/0.10.5/mGBA-0.10.5-win32-installer.exe'
$url64       = 'https://github.com/mgba-emu/mgba/releases/download/0.10.5/mGBA-0.10.5-win64-installer.exe'
$checksum32  = '90b19d1d8871e306133c6d428e2c78a9670746815894f370e0e616a7373083d3'
$checksum64  = 'edd0454b8fe69f20dc2f0b47f2cfc32a14e3848550762ffbb3d782e649669c6b'

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'EXE'
  url            = $url32
  url64Bit       = $url64
  checksum       = $checksum32
  checksum64     = $checksum64
  checksumType   = 'sha256'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

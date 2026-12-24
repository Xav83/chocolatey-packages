$ErrorActionPreference = 'Stop'

$packageName = 'mgba'
$url32       = 'https://github.com/mgba-emu/mgba/releases/download/0.11.0/mGBA-0.11.0-win32-installer.exe'
$url64       = 'https://github.com/mgba-emu/mgba/releases/download/0.11.0/mGBA-0.11.0-win64-installer.exe'
$checksum32  = '5f6084a55d6c7d6e6ebcaee8aa650522b1692ffe7f00b13527bad9cbd09169a5'
$checksum64  = '9ed392c85da8572153a86faf4cbbb8cdcb5188685c48bf0f09472359b9ebdb34'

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

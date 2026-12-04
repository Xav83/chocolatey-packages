$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/manga-download/hakuneko/releases/download/nightly-20200705.1/hakuneko-desktop_8.3.4_windows-setup_i386.exe'
$url64       = 'https://github.com/manga-download/hakuneko/releases/download/nightly-20200705.1/hakuneko-desktop_8.3.4_windows-setup_amd64.exe'
$checksum32  = '54b74261b9b82888ad4d5393c8a966b254e7c402b81ee80627c6340c2b1d4ea5'
$checksum64  = 'bb4700ddd1fdcc20fe93b47c29e1bc1a5eaf6157bb6c1ec8799ffedb3c946ee0'

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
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

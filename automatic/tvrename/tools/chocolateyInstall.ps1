$ErrorActionPreference = 'Stop'

$packageName = 'tvrename'
$url32       = 'https://github.com/TV-Rename/tvrename/releases/download/v5.3.3/TVRename-v5.3.3-Installer.exe'
$checksum32  = 'f36f1c9236f0205fc205b1f13b6879d1af7fc6fc7488b7a7ba5fd725a24be624'

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'EXE'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

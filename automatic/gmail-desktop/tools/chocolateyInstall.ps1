$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/timche/gmail-desktop/releases/download/v3.0.0-alpha.35/gmail-desktop-3.0.0-alpha.35-win.exe'
$checksum64  = 'c109375b8188d0b1e8a8aed486a0a11b46a27b86f90d705b4b861a981e854836'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = ''
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

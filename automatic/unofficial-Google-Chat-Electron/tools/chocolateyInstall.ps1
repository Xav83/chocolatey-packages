$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/ankurk91/google-chat-electron/releases/download/2.20.0/google-chat-electron-setup-win-x64-2.20.0.exe'
$checksum64  = 'afd2d3a3a4d3f454e2e1cc7eca69762f456f2f1768cf775e12306c8c21588161'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

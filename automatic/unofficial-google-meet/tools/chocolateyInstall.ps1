$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/arjun-g/google-meet-desktop/releases/download/v1.2.0/Google.Meet.Setup.1.2.0.exe'
$checksum64  = '008b648adb6665e17a4e25f4d5f0872f62665a69593e13cd9980ad585e26b484'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'   # NSIS (electron-builder)
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

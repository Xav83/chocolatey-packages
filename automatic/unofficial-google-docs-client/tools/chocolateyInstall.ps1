$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Comp-Labs/Google-Docs/releases/download/v2022.12.1/Google-Docs-win-2022.12.1.exe'
$checksum64  = 'dc32dc45d4ed9c7a042693ac9cc47863ed2fb677156229f4b816122d055d6ae9'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'   # NSIS installer (electron-builder): '/VERYSILENT' is Inno Setup's switch
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

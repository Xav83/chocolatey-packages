$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Suwayomi/Tachidesk-JUI/releases/download/v1.3.2/Tachidesk-JUI-windows-x64-1.3.2.msi'
$checksum64  = 'a27dfd122d4cc7612f2532abfedbb4f9cd2301bb23c359896f641a69994fd373'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'MSI'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/q'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

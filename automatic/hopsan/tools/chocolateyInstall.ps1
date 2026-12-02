$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/Hopsan/hopsan/releases/download/v2.24.4/Hopsan-2.24.4-win64-with_compiler-installer.exe'
$checksum64  = '8388cd61cc8ed98109d3401ef7f0685b42be21db89e1ca5958a1f545b63d3510'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/SILENT'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/setvisible/ArrowDL/releases/download/v4.2.3/ArrowDL_x64_Setup.exe'
$checksum64  = '17a64340635605493b3876daf370b93bf551b8d02f1b5afd5d4583a70844c6a1'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

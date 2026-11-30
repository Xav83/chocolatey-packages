$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/setvisible/ArrowDL/releases/download/v4.2.1/ArrowDL_x64_Setup.exe'
$checksum64  = '4e0dfbff7aef871e550ecd98e2c0b4124350ca963888735e82127e3cfe0ffa38'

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

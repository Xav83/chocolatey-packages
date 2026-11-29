$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/grame-cncm/faust/releases/download/2.95.5/Faust-2.95.5-win64.exe'
$checksum64  = '2f834c09f59e0af4f541b23a9dc9b6525d0cfd9499989ee3b1754c5876134f7f'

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

$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/athensresearch/athens/releases/download/v2.0.0/Athens-Setup-2.0.0.exe'
$checksum64  = 'c6c4037a6e85fda451acfc3137df143187e58e735faa97e8bcf11c92d8ec11db'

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

$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.237/Rare-1.12.0.237-x86_64.msi'
$checksum64  = 'f5e764f761896ea8cfb0b3805758101b6c2618deb0c5a57375c6135fade14e7a'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'MSI'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/qn'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

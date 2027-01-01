$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/joncampbell123/dosbox-x/releases/download/dosbox-x-v2027.01.01/dosbox-x-winXP-2027.01.01-setup.exe'
$checksum64  = 'ab220186e4ff3a8b8105570b329e8cae185a2b37c24e6528a93c5e17c2703fc3'

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SP- /SUPPRESSMSGBOXES'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

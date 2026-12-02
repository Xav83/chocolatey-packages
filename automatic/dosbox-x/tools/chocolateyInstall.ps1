$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/joncampbell123/dosbox-x/releases/download/dosbox-x-v2026.12.01/dosbox-x-winXP-2026.12.01-setup.exe'
$checksum64  = 'b872a59557766df111ff445b671dd00290d775b026c375613836a997e13279ff'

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

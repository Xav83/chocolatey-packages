$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/internxt/drive-desktop/releases/download/v2.7.4/Internxt-Setup-2.7.4.exe'
$checksum64  = '8d324e7f24a7aa4ba72520ba9c842ec5d9b2e96efe5ef50e52fb390f524abbda'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'   # NSIS (electron-builder)
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

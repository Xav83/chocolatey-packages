$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/TDesktop-x64/tdesktop/releases/download/v1.2.7/64Gram-setup-x64.1.2.7.exe'
$checksum64  = 'b37fa1e3f1460985233782b5be60a0dd8250df02f69b0b8a0f4bdaf64cef6994'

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

$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/TDesktop-x64/tdesktop/releases/download/v1.2.15/64Gram-x64.1.2.15.exe'
$checksum64  = '07a807908a7554dd91e4fe5db3f5d8f84a22634a07d331f7535dc667f6833d6c'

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

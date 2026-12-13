$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/TDesktop-x64/tdesktop/releases/download/v1.2.16/64Gram-x64.1.2.16.exe'
$checksum64  = '3af937ab82fbe4304ab36d7a710f6b1282cbca788f6874a4f0edbf79ca27293d'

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

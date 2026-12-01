$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/TDesktop-x64/tdesktop/releases/download/v1.2.14/64Gram-x64.1.2.14.exe'
$checksum64  = 'a08a8de49e23af80c4f1cfda9027af5fe5658cb03c457fd2b512386f1c1a5173'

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

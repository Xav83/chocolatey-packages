$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/super-productivity/super-productivity/releases/download/v20.2.0/Super-Productivity-Setup-x64.exe'
$checksum64  = 'bc6e4dda0aa10be93ad7014f49beb5673a29a2b42ad25e2341ec6c08e6c2b123'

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

$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/conan-io/conan/releases/download/2.34.0/conan-2.34.0-windows-i686-installer.exe'
$url64       = 'https://github.com/conan-io/conan/releases/download/2.34.0/conan-2.34.0-windows-x86_64-installer.exe'
$checksum32  = '5c5fc0e4090b458457af2398e4c6f8f954163761e0c856715c78bfea05ca6b94'
$checksum64  = 'd161e18eda229ebd5bc86435580c64296c93fa4cd1d03cca455280bb30754fa7'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url32
  url64Bit       = $url64
  checksum       = $checksum32
  checksum64     = $checksum64
  checksumType   = 'sha256'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

# Add conan to PATH
$pp = Get-PackageParameters
if (!$pp['PathType']) { $pp['PathType'] = 'User' }

$conan_path = "C:\Program Files\Conan\conan"
Install-ChocolateyPath -PathToInstall $conan_path -PathType $pp['PathType']

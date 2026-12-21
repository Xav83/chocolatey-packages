$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/conan-io/conan/releases/download/2.36.0/conan-2.36.0-windows-i686-installer.exe'
$url64       = 'https://github.com/conan-io/conan/releases/download/2.36.0/conan-2.36.0-windows-x86_64-installer.exe'
$checksum32  = '267919289ee93fdbb9741b8fbd43751c5036349ed6baebb026db1a4814e54cf2'
$checksum64  = '0d67ea28bcd7b04e6fb71e479294ba04988d3af52ecc736085142b244c5c834a'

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

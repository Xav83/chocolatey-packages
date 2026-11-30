$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/conan-io/conan/releases/download/2.35.0/conan-2.35.0-windows-i686-installer.exe'
$url64       = 'https://github.com/conan-io/conan/releases/download/2.35.0/conan-2.35.0-windows-x86_64-installer.exe'
$checksum32  = '69ab9b1528884a2f008447279d02110226136fa6965a2c0a46674efb193e0a22'
$checksum64  = '427d1c6d7e2027766df56956a0d3904529d232dc55cb59be3ffb228027e5b421'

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

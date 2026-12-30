$ErrorActionPreference = 'Stop'

$url32         = 'https://github.com/conan-io/conan/releases/download/2.36.0/conan-2.36.0-windows-i686-installer.exe'
$url64         = 'https://github.com/conan-io/conan/releases/download/2.36.0/conan-2.36.0-windows-x86_64-installer.exe'
$checksum32    = '267919289ee93fdbb9741b8fbd43751c5036349ed6baebb026db1a4814e54cf2'
$checksum64    = '0d67ea28bcd7b04e6fb71e479294ba04988d3af52ecc736085142b244c5c834a'
$urlArm64      = 'https://github.com/conan-io/conan/releases/download/2.36.0/conan-2.36.0-windows-arm64-installer.exe'
$checksumArm64 = '80c1f71b2b1a5b50f41175ce4ca60dcdd73aae24ebd05c8923de6d8ca99bbf5e'

# Windows on ARM: Chocolatey has no ARM64 URL and would install the x64 build, which runs emulated.
# Windows' architecture is read from the registry: this process may itself run emulated (as x64).
# The ARM64 installer is the same Inno Setup script (64-bit mode on x64 and ARM64): it installs to
# the same folder, so the PATH entry below is the same.
$osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
if ($osArch -eq 'ARM64') {
  Write-Host 'Windows on ARM: installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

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

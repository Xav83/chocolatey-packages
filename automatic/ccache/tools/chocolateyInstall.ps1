$ErrorActionPreference = 'Stop'

$packageName   = $env:ChocolateyPackageName
$url64         = 'https://github.com/ccache/ccache/releases/download/v4.14.4/ccache-4.14.4-windows-x86_64.zip'
$checksum64    = 'e3084bd3660319dd27d561edb95e33a926b11ca1617985ea50ed8a2ec24fe80e'
$urlArm64      = 'https://github.com/ccache/ccache/releases/download/v4.14.4/ccache-4.14.4-windows-aarch64.zip'
$checksumArm64 = 'e69a95ddc9772eb14dda60fd1e0cbb7b4b16f8a92f130654139f7f3edebc2b15'

# Windows on ARM: Chocolatey has no ARM64 URL and would install the x64 build, which runs emulated.
# Windows' architecture is read from the registry: this process may itself run emulated (as x64).
$osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
if ($osArch -eq 'ARM64') {
  Write-Host 'Windows on ARM: installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'ZIP'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

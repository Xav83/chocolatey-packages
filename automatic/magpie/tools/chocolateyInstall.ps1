$ErrorActionPreference = 'Stop'

$url64         = 'https://github.com/Blinue/Magpie/releases/download/v0.13.1/Magpie-v0.13.1-x64.zip'
$checksum64    = '8a23bbaff3283e18624f946dd1c6b408cef69f0ab4a42efaf215d816eb89f838'
$urlArm64      = 'https://github.com/Blinue/Magpie/releases/download/v0.13.1/Magpie-v0.13.1-ARM64.zip'
$checksumArm64 = '9d67e929757f0970ccd6d53c22c35249ce40578781671c09d687945377c65d58'

# Windows on ARM: Chocolatey has no ARM64 URL and would install the x64 build, which runs emulated.
# Windows' architecture is read from the registry: this process may itself run emulated (as x64).
# Both zips hold the same files (Magpie.exe, TouchHelper.exe, Updater.exe...), so the shims are the same.
$osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
if ($osArch -eq 'ARM64') {
  Write-Host 'Windows on ARM: installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

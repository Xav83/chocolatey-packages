$ErrorActionPreference = 'Stop'

$url64         = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.246/Rare-1.12.0.246-x86_64.msi'
$checksum64    = 'a1be2cd6c72e1daa1b44ffdf0f36a031dfdd791aa8b1d7c0b543f129ed02f698'
$urlArm64      = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.246/Rare-1.12.0.246-arm64.msi'
$checksumArm64 = '7dbf0ad52049ec8507dce8186afcd299d58e47af6368327437a68b001aae8f47'

# Windows on ARM: Chocolatey has no ARM64 URL and would install the x64 build, which runs emulated.
# Windows' architecture is read from the registry: this process may itself run emulated (as x64).
$osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
if ($osArch -eq 'ARM64') {
  Write-Host 'Windows on ARM: installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'MSI'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/qn'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

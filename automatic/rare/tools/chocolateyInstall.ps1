$ErrorActionPreference = 'Stop'

$url64         = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.237/Rare-1.12.0.237-x86_64.msi'
$checksum64    = 'f5e764f761896ea8cfb0b3805758101b6c2618deb0c5a57375c6135fade14e7a'
$urlArm64      = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.237/Rare-1.12.0.237-arm64.msi'
$checksumArm64 = 'cf54f956d874be1724ce23f647a46e5dcd3f4f6f9aa74ede6786ce3465ade1dd'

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

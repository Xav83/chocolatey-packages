$ErrorActionPreference = 'Stop'

$url64         = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.247/Rare-1.12.0.247-x86_64.msi'
$checksum64    = 'a4405496db777a9386b3d0890ec86c342f411e395eaab9bdaf095e4d0c499fc7'
$urlArm64      = 'https://github.com/RareDevs/Rare/releases/download/1.12.0.247/Rare-1.12.0.247-arm64.msi'
$checksumArm64 = '0ed85ed428772d4f1deaefacd595f80d309fab457e22f49d3af3d8989490c8eb'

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

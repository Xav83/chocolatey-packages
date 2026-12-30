$ErrorActionPreference = 'Stop'

$packageName   = 'cairoshell'
$url32         = 'https://github.com/cairoshell/cairoshell/releases/download/v0.4.434/CairoSetup_32bit.exe'
$url64         = 'https://github.com/cairoshell/cairoshell/releases/download/v0.4.434/CairoSetup_64bit.exe'
$checksum32    = '483ac0d69dbae4d96c6a74a27b6b9faa1e40e3c1c016fd9022edfa4509b9d94c'
$checksum64    = 'dc22970c3b80af4298aab1a664f0785fcef906adb0eb897a14d814916d0625c5'
$urlArm64      = 'https://github.com/cairoshell/cairoshell/releases/download/v0.4.434/CairoSetup_ARM64.exe'
$checksumArm64 = 'aa5675d6cb94d84e5777daf24705572479c7812ff4fb319f8325799143165e5d'

# Windows on ARM: Chocolatey has no ARM64 URL and would install the x64 build, which runs emulated.
# Windows' architecture is read from the registry: this process may itself run emulated (as x64).
# The ARM64 installer is built from the same NSIS script as the x64 one (same '/S', same folder
# '$PROGRAMFILES64\Cairo Shell', same uninstall entry): only the packaged files differ.
$osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
if ($osArch -eq 'ARM64') {
  Write-Host 'Windows on ARM: installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'EXE'
  url            = $url32
  url64Bit       = $url64
  checksum       = $checksum32
  checksum64     = $checksum64
  checksumType   = 'sha256'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}

Get-Process -Name CairoDesktop -ErrorAction SilentlyContinue | Stop-Process

Install-ChocolateyPackage @packageArgs

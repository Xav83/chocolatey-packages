$ErrorActionPreference = 'Stop'

$packageName = 'cairoshell'
$url32       = 'https://github.com/cairoshell/cairoshell/releases/download/v0.4.434/CairoSetup_32bit.exe'
$url64       = 'https://github.com/cairoshell/cairoshell/releases/download/v0.4.434/CairoSetup_64bit.exe'
$checksum32  = '483ac0d69dbae4d96c6a74a27b6b9faa1e40e3c1c016fd9022edfa4509b9d94c'
$checksum64  = 'dc22970c3b80af4298aab1a664f0785fcef906adb0eb897a14d814916d0625c5'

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

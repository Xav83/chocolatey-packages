$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/2fast-team/2fast/releases/download/v1.5.2/Project2FA.UWP_1.5.2.0_StoreInstaller.zip'
$checksum64  = '0019aa2e7a1a4f6126f6c28f8d85f263962e63eee6af6f97cafba7617f886339'

$toolsPath = Split-Path $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = $toolsPath
}

Install-ChocolateyZipPackage @packageArgs

if (Test-Path $toolsPath/install.ps1) { . $toolsPath/install.ps1 }

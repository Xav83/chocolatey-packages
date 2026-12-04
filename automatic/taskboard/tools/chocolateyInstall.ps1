$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/kiswa/TaskBoard/releases/download/v1.0.2/TaskBoard_v1.0.2.zip'
$checksum64  = '7138c929b0e3b08f0a26d61b526e849ee894a02e9225802a6976997f380fe9ad'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
}
Install-ChocolateyZipPackage @packageArgs

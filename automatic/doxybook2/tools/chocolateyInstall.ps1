$ErrorActionPreference = 'Stop'

$packageName = $env:ChocolateyPackageName
$url32       = 'https://github.com/matusnovak/doxybook2/releases/download/v1.5.0/doxybook2-windows-win32-v1.5.0.zip'
$url64       = 'https://github.com/matusnovak/doxybook2/releases/download/v1.5.0/doxybook2-windows-win64-v1.5.0.zip'
$checksum32  = 'e4e07ff93d1771d70ff7f3fc71914b0be4f3fc8243885da168adfedd65336038'
$checksum64  = 'a0f25d85183db729fa76149129f3fbed55eec6a406ed38d1a7c04a9d000636e2'

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'ZIP'
  url            = $url32
  url64Bit       = $url64
  checksum       = $checksum32
  checksum64     = $checksum64
  checksumType   = 'sha256'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

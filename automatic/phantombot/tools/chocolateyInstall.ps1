$ErrorActionPreference = 'Stop'

$packageName = $env:ChocolateyPackageName
$url32       = 'https://github.com/PhantomBot/PhantomBot/releases/download/v3.25.0.0/PhantomBot-3.25.0.0-win.zip'
$checksum32  = '2eca9940349791a8e1e0d770674cb67eb3c547d3ee6b99fd75a1d87f196f58f4'

$pp = Get-PackageParameters

$install_dir = if ($pp.InstallDir) { $pp.InstallDir } else { Split-Path $MyInvocation.MyCommand.Definition }

$packageArgs = @{
  packageName    = $packageName
  fileType       = 'ZIP'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  unzipLocation  = $install_dir
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

$ErrorActionPreference = 'Stop'

$packageName = $env:ChocolateyPackageName
$url32       = 'https://github.com/PhantomBot/PhantomBot/releases/download/v3.24.8.0/PhantomBot-3.24.8.0-win.zip'
$checksum32  = 'a2f93c390bc7f58cc67fa5c95e8b515313b180b802cb67fb33c66f08f28b205f'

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

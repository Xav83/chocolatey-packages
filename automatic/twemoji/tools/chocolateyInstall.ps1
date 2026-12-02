$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/13rac1/twemoji-color-font/releases/download/v15.1.0/TwitterColorEmoji-SVGinOT-Win-15.1.0.zip'
$checksum32  = 'c2155138f64dd8ce05f0267b50306d487dd0c85c1a25cd0d98d8d6b2ea40e039'

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
  fileType       = 'ZIP'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  unzipLocation  = Split-Path $MyInvocation.MyCommand.Definition
  validExitCodes = @(0)
}
Install-ChocolateyZipPackage @packageArgs

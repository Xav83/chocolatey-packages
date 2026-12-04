$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/ciderapp/Cider/releases/download/v1.6.3/Cider-Setup-1.6.3.exe'
$checksum32  = '2c2528696fe0c9d31ea2a89782b6e591cf82901c0687bb4c580546a54f92e4d4'

$packageArgs = @{
  packageName    = $Env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

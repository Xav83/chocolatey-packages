$ErrorActionPreference = 'Stop'

# A single installer for 32-bit and 64-bit Windows: it installs the matching SuperF4.
$url       = 'https://github.com/stefansundin/superf4/releases/download/v1.4/SuperF4-1.4.exe'
$checksum  = 'dea3dcae56acabada707a1c3ee0422fefa1f280aa3ca2c28c52714e16db060d2'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url
  checksum       = $checksum
  checksumType   = 'sha256'
  silentArgs     = '/S'   # NSIS installer
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

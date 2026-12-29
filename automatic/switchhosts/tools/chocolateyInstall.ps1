$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/oldj/SwitchHosts/releases/download/v5.0.4/SwitchHosts-5.0.4-windows-x86-setup.exe'
$checksum32  = 'e3ec9ca91b967adcd021d405e59b8a8576154de1e3429c0d9ca107fbb624946a'
$url64       = 'https://github.com/oldj/SwitchHosts/releases/download/v5.0.4/SwitchHosts-5.0.4-windows-x64-setup.exe'
$checksum64  = '88c3377a2616014ae3c19af9b2d7750c736240945bc3a4031a85dcd6fe2a3507'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'EXE'
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}
Install-ChocolateyPackage @packageArgs

$ErrorActionPreference = 'Stop'

# 64-bit only: Sharik is a Flutter app, and Flutter builds 64-bit Windows apps only (even though
# the MSI itself is a 32-bit package).
$url64       = 'https://github.com/marchellodev/sharik/releases/download/v3.1/sharik_v3.1_windows.msi'
$checksum64  = 'e76ed364da3082c48f84f5e9b1da494023d77e18049318ef0f9b58b3b0982f88'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'MSI'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 3010, 1641)   # 3010 / 1641: success, reboot required
}
Install-ChocolateyPackage @packageArgs

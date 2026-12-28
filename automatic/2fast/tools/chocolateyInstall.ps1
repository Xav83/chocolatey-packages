$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/2fast-team/2fast/releases/download/v1.5.3/Project2FA.UWP_1.5.3.0_Preview1.zip'
$checksum64  = '30f4b013c35834f763bf96d3bdc7f1b883fea9c1b641d7f03ef57e28545d9ebb'

$toolsPath = Split-Path $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  unzipLocation  = $toolsPath
}

Install-ChocolateyZipPackage @packageArgs

# The zip is a sideloading kit: an MSIX bundle signed with a self-signed certificate, the framework
# packages it needs, and Microsoft's Install.ps1. That script isn't used: it asks for a developer
# license (not needed to sideload since Windows 10 2004), fails without one, and still returns
# success. Its two steps are done here instead.
$bundle      = Get-ChildItem $toolsPath -Filter '*.msixbundle' | Select-Object -First 1
$certificate = Get-ChildItem $toolsPath -Filter '*.cer' | Select-Object -First 1
if (!$bundle -or !$certificate) { throw "The zip doesn't contain the expected .msixbundle and .cer files." }

# 1. Trust the bundle's certificate (machine 'Trusted People' store).
Write-Host "Importing the certificate $($certificate.Name) into the Trusted People store"
Import-Certificate -FilePath $certificate.FullName -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' | Out-Null

# 2. Install the bundle for the current user, with the framework packages for this architecture.
$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
$dependencies = @(Get-ChildItem "$toolsPath\Dependencies\$arch" -Filter '*.appx' -ErrorAction SilentlyContinue |
  Select-Object -ExpandProperty FullName)
$appxArgs = @{ Path = $bundle.FullName; ForceApplicationShutdown = $true }
if ($dependencies.Count -gt 0) { $appxArgs.DependencyPath = $dependencies }

# Sideloading is on by default since Windows 10 2004, but off on older versions and on Windows Server,
# and can be turned off by a policy. Then the install fails with 0x80073CFF: with the
# '/EnableSideloading' package parameter, turn it on (as the 'Sideload apps' setting does) and retry.
$pp = Get-PackageParameters
Write-Host "Installing $($bundle.Name)"
try {
  Add-AppxPackage @appxArgs
} catch {
  if ($_.Exception.HResult -ne -2147009281 -and $_.Exception.Message -notmatch '0x80073CFF') { throw }

  if (!$pp['EnableSideloading']) {
    throw ("Sideloading is disabled on this machine, and 2fast is installed by sideloading. Enable it " +
      "(Settings > Privacy & security > For developers, or 'Sideload apps' on older Windows versions), " +
      "or install the package with --params '/EnableSideloading' to let it enable sideloading.")
  }

  Write-Host 'Sideloading is disabled: enabling it (/EnableSideloading). It stays enabled after an uninstall.'
  $unlockKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'
  if (!(Test-Path $unlockKey)) { New-Item $unlockKey -Force | Out-Null }
  New-ItemProperty $unlockKey -Name 'AllowAllTrustedApps' -Value 1 -PropertyType DWord -Force | Out-Null

  # A group policy can still forbid it: the error is then raised again here.
  Add-AppxPackage @appxArgs
}

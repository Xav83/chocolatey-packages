$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/2fast-team/2fast/releases/download/v1.5.2/Project2FA.UWP_1.5.2.0_StoreInstaller.zip'
$checksum64  = '0019aa2e7a1a4f6126f6c28f8d85f263962e63eee6af6f97cafba7617f886339'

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
Write-Host "Installing $($bundle.Name)"
if ($dependencies.Count -gt 0) {
  Add-AppxPackage -Path $bundle.FullName -DependencyPath $dependencies -ForceApplicationShutdown
} else {
  Add-AppxPackage -Path $bundle.FullName -ForceApplicationShutdown
}

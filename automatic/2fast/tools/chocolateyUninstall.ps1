$ErrorActionPreference = 'Stop'

# The install registers the app as an MSIX package for the current user, and imports the self-signed
# certificate of the bundle into the machine's 'Trusted People' store. Removing the package folder
# leaves both: remove them here. The framework packages it installs (VCLibs, UI.Xaml, .NET Native...)
# are shared with other apps and are kept.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# App identity name, as in the bundle manifest (also the Microsoft Store app's).
$appName = '38343JanPhilippWeber.2fastTwoFactorAuthenticatorSu'

$apps = @(Get-AppxPackage -Name $appName)
if ($apps.Count -eq 0) {
  Write-Warning "2fast is not installed for the current user: nothing to remove."
}
foreach ($app in $apps) {
  Write-Host "Removing $($app.PackageFullName)"
  Remove-AppxPackage -Package $app.PackageFullName
}

# The certificate shipped next to the bundle: remove it from 'Trusted People' if it is there.
Get-ChildItem $toolsDir -Filter '*.cer' | ForEach-Object {
  $thumbprint = (New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $_.FullName).Thumbprint
  $cert = "Cert:\LocalMachine\TrustedPeople\$thumbprint"
  if (Test-Path $cert) {
    Write-Host "Removing the certificate $thumbprint from the Trusted People store"
    Remove-Item $cert
  }
}

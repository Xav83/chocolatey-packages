$ErrorActionPreference = 'Stop'

# The app is registered as 'Google Chat' (the Electron app it replaces is 'Google Chat Electron':
# the exact name doesn't match it).
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Google Chat'

if ($keys.Count -eq 1) {
  $packageArgs = @{
    packageName    = $env:ChocolateyPackageName
    fileType       = 'EXE'
    silentArgs     = '/S'
    file           = ($keys[0].UninstallString -replace '^"|"$', '')
    validExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @packageArgs
} elseif ($keys.Count -eq 0) {
  Write-Warning "$env:ChocolateyPackageName has already been uninstalled by other means."
} else {
  Write-Warning "$($keys.Count) matches found: to avoid accidental data loss, no program was uninstalled."
  $keys | ForEach-Object { Write-Warning "- $($_.DisplayName)" }
}

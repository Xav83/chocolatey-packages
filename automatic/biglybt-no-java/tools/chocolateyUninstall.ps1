$ErrorActionPreference = 'Stop'

# install4j installer: BiglyBT is registered with its own 'uninstall.exe', whose silent switch is '-q'.
# Chocolatey's auto-uninstaller doesn't know install4j, so run it here.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'BiglyBT'

if ($keys.Count -eq 1) {
  # UninstallString: '"<path>\uninstall.exe"' (quoted or not)
  $uninstaller = $keys[0].UninstallString -replace '^"([^"]+)".*$', '$1'
  $packageArgs = @{
    packageName    = $env:ChocolateyPackageName
    fileType       = 'EXE'
    silentArgs     = '-q'
    file           = $uninstaller
    validExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @packageArgs
} elseif ($keys.Count -eq 0) {
  Write-Warning "$env:ChocolateyPackageName has already been uninstalled by other means."
} else {
  Write-Warning "$($keys.Count) matches found: to avoid accidental data loss, no program was uninstalled."
  $keys | ForEach-Object { Write-Warning "- $($_.DisplayName)" }
}

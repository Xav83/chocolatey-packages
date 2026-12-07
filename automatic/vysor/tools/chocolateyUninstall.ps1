$ErrorActionPreference = 'Stop'

# Squirrel installer: Vysor is installed for the current user (%LOCALAPPDATA%\vysor) and registered
# with 'Update.exe --uninstall'. Chocolatey's auto-uninstaller doesn't know Squirrel's silent switch,
# so run it here.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Vysor'

if ($keys.Count -eq 1) {
  # UninstallString: '"<path>\Update.exe" --uninstall'
  $updateExe = $keys[0].UninstallString -replace '^"([^"]+)".*$', '$1'
  $packageArgs = @{
    packageName    = $env:ChocolateyPackageName
    fileType       = 'EXE'
    silentArgs     = '--uninstall -s'
    file           = $updateExe
    validExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @packageArgs

  # Update.exe can't delete itself: Squirrel leaves it in the app folder, marked with a '.dead' file,
  # with a few other files. Remove that folder now that it has exited. (The settings, in
  # %APPDATA%\vysor, are kept.)
  $appDir = Split-Path -Parent $updateExe
  if (Test-Path (Join-Path $appDir '.dead')) {
    Remove-Item $appDir -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path $appDir) { Write-Warning "Could not remove $appDir completely: delete it manually." }
  }
} elseif ($keys.Count -eq 0) {
  Write-Warning "$env:ChocolateyPackageName has already been uninstalled by other means."
} else {
  Write-Warning "$($keys.Count) matches found: to avoid accidental data loss, no program was uninstalled."
  $keys | ForEach-Object { Write-Warning "- $($_.DisplayName)" }
}

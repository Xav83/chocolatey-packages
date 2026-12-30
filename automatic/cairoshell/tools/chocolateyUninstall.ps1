$ErrorActionPreference = 'Stop'

# NSIS installer, registered with its own 'RemoveCairo.exe'. Chocolatey's auto-uninstaller doesn't detect
# it and skips it (while reporting a success), so run it here.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Cairo Desktop Environment'

if ($keys.Count -eq 1) {
  # The uninstaller quits silently, without an error code, when Cairo is running: stop it first.
  # Wait for it to exit, or its folder may still be in use when the uninstaller removes it.
  $running = Get-Process -Name CairoDesktop -ErrorAction SilentlyContinue
  if ($running) {
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 30 -ErrorAction SilentlyContinue
  }

  # UninstallString: '"<path>\RemoveCairo.exe"' (quoted or not)
  $uninstaller = $keys[0].UninstallString -replace '^"([^"]+)".*$', '$1'
  $packageArgs = @{
    packageName    = $env:ChocolateyPackageName
    fileType       = 'EXE'
    silentArgs     = '/S'
    file           = $uninstaller
    validExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @packageArgs

  # The NSIS uninstaller relaunches itself from %TEMP% and returns at once: wait until it has emptied
  # its folder (it removes the whole folder, see RMDir /r in its script).
  $installDir = Split-Path $uninstaller
  for ($i = 0; ($i -lt 60) -and (Test-Path $installDir) -and (Get-ChildItem $installDir -Force); $i++) { Start-Sleep -Seconds 1 }
  if ((Test-Path $installDir) -and (Get-ChildItem $installDir -Force)) {
    Write-Warning "Cairo's uninstaller is still running: '$installDir' may stay for a while."
  } else {
    # Its files are gone, but the folder itself can be left if it was still in use: remove it if empty.
    Start-Sleep -Seconds 2
    Remove-Item $installDir -Force -ErrorAction SilentlyContinue
  }
} elseif ($keys.Count -eq 0) {
  Write-Warning "$env:ChocolateyPackageName has already been uninstalled by other means."
} else {
  Write-Warning "$($keys.Count) matches found: to avoid accidental data loss, no program was uninstalled."
  $keys | ForEach-Object { Write-Warning "- $($_.DisplayName)" }
}

# Cairo's uninstaller doesn't remove the Start menu shortcut its installer creates (all users). Kept
# when several matches were found, as Cairo is then still installed.
$shortcut = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Cairo Desktop.lnk'
if (($keys.Count -le 1) -and (Test-Path $shortcut)) { Remove-Item $shortcut -Force }

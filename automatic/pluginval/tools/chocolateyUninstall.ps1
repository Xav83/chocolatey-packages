$ErrorActionPreference = 'Stop'

# The install script adds the tools folder to the user PATH (Install-ChocolateyPath): remove it.
# The package files themselves are removed by Chocolatey with the package folder.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

if (Get-Command Uninstall-ChocolateyPath -ErrorAction SilentlyContinue) {
  Uninstall-ChocolateyPath -PathToUninstall $toolsDir -PathType User
} else {
  # Chocolatey older than 2.2.0, without Uninstall-ChocolateyPath. The variables in the user PATH
  # (e.g. %USERPROFILE%) are kept as they are.
  $userPath = Get-EnvironmentVariable -Name 'Path' -Scope User -PreserveVariables
  $entries  = @($userPath -split ';' | Where-Object { $_ })
  $kept     = @($entries | Where-Object { $_.TrimEnd('\') -ne $toolsDir.TrimEnd('\') })
  if ($kept.Count -ne $entries.Count) {
    Write-Host "Removing $toolsDir from the user PATH"
    Set-EnvironmentVariable -Name 'Path' -Value ($kept -join ';') -Scope User
  }
}

$ErrorActionPreference = 'Stop'

# The install script adds the Conan folder to the user or machine PATH (Install-ChocolateyPath,
# '/PathType' package parameter): remove it from both, since the scope used at install is not known
# here. The Inno Setup uninstaller, run afterwards by Chocolatey's auto-uninstaller, doesn't remove it.
$conanPath = "C:\Program Files\Conan\conan"

foreach ($scope in 'User', 'Machine') {
  if (Get-Command Uninstall-ChocolateyPath -ErrorAction SilentlyContinue) {
    Uninstall-ChocolateyPath -PathToUninstall $conanPath -PathType $scope
  } else {
    # Chocolatey older than 2.2.0, without Uninstall-ChocolateyPath. The variables in the PATH
    # (e.g. %USERPROFILE%) are kept as they are.
    $path    = Get-EnvironmentVariable -Name 'Path' -Scope $scope -PreserveVariables
    $entries = @($path -split ';' | Where-Object { $_ })
    $kept    = @($entries | Where-Object { $_.TrimEnd('\') -ne $conanPath })
    if ($kept.Count -ne $entries.Count) {
      Write-Host "Removing $conanPath from the $($scope.ToLower()) PATH"
      Set-EnvironmentVariable -Name 'Path' -Value ($kept -join ';') -Scope $scope
    }
  }
}

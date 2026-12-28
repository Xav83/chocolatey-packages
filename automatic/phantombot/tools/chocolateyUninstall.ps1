$ErrorActionPreference = 'Stop'

# With the '/InstallDir' package parameter, the zip is extracted outside the package folder, and
# Chocolatey doesn't remove it. Install-ChocolateyZipPackage records the extracted files in
# '<zip name>.txt' in the package folder: Uninstall-ChocolateyZipPackage removes them, including the
# 'PhantomBot-<version>' folder (with the bot's configuration and database, as for the default
# location, where the whole package folder is removed).
# The package folder is the parent of this script's 'tools' folder. (Chocolatey's package folder
# environment variable is reserved for its own helpers: rule CPMR0072.)
$packageFolder = Split-Path -Parent $PSScriptRoot
Get-ChildItem $packageFolder -Filter 'PhantomBot-*.zip.txt' | ForEach-Object {
  Uninstall-ChocolateyZipPackage -PackageName $env:ChocolateyPackageName -ZipFileName ($_.Name -replace '\.txt$', '')
}

$ErrorActionPreference = 'Stop'

# With the '/InstallDir' package parameter, the zip is extracted outside the package folder, and
# Chocolatey doesn't remove it. Install-ChocolateyZipPackage records the extracted files in
# '<zip name>.txt' in the package folder: Uninstall-ChocolateyZipPackage removes them, including the
# 'PhantomBot-<version>' folder (with the bot's configuration and database, as for the default
# location, where the whole package folder is removed).
Get-ChildItem $env:ChocolateyPackageFolder -Filter 'PhantomBot-*.zip.txt' | ForEach-Object {
  Uninstall-ChocolateyZipPackage -PackageName $env:ChocolateyPackageName -ZipFileName ($_.Name -replace '\.txt$', '')
}

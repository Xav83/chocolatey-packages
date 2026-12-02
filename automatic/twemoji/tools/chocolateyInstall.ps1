$ErrorActionPreference = 'Stop'

$url32       = 'https://github.com/13rac1/twemoji-color-font/releases/download/v15.1.0/TwitterColorEmoji-SVGinOT-Win-15.1.0.zip'
$checksum32  = 'c2155138f64dd8ce05f0267b50306d487dd0c85c1a25cd0d98d8d6b2ea40e039'

$fontFile = 'TwitterColorEmoji-SVGinOT.ttf'

# Unpacked to Chocolatey's temp folder, not to the package folder: only the font is needed, and it
# is copied to the Windows Fonts folder. (The zip's install.cmd isn't used: it needs Python and
# fonttools, and replaces the Windows emoji fonts.)
# ($env:TEMP is Chocolatey's temp folder during an install.)
$unzipDir = Join-Path $env:TEMP "$env:ChocolateyPackageName\$env:ChocolateyPackageVersion\font"

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  url            = $url32
  checksum       = $checksum32
  checksumType   = 'sha256'
  unzipLocation  = $unzipDir
}
Install-ChocolateyZipPackage @packageArgs

# The zip has a versioned top folder ('TwitterColorEmoji-SVGinOT-Win-<v>\').
$fontPath = Get-ChildItem $unzipDir -Filter $fontFile -Recurse | Select-Object -First 1 -ExpandProperty FullName
if (!$fontPath) { throw "$fontFile not found in the downloaded zip." }

# Upgrade or reinstall: remove the font installed before, so that the new file can replace it.
$fontsDir = (New-Object -ComObject Shell.Application).Namespace(0x14).Self.Path
if (Test-Path (Join-Path $fontsDir $fontFile)) {
  Write-Host "Removing the previously installed $fontFile"
  $null = Uninstall-ChocolateyFont $fontFile
}

# Installed for all users, as 'Twitter Color Emoji SVGinOT'. Install-ChocolateyFont only warns on failure.
$result = Install-ChocolateyFont $fontPath
if ($result -ne 0) {
  throw "$fontFile could not be installed (see the warnings above). If the font is in use, close the applications using it and try again."
}

Remove-Item $unzipDir -Recurse -Force -ErrorAction SilentlyContinue

$ErrorActionPreference = 'Stop'

$fontFile = 'TwitterColorEmoji-SVGinOT.ttf'

# Removes the font from the Windows Fonts folder and the registry. Uninstall-ChocolateyFont only
# warns on failure (e.g. a file in use): the package is still removed, and the font file is then
# left in the Fonts folder.
$result = Uninstall-ChocolateyFont $fontFile
if ($result -ne 0) {
  Write-Warning "$fontFile could not be removed completely (see above). Close the applications using it, then delete it from the Fonts settings."
}

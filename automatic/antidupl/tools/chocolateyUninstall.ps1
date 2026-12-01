$ErrorActionPreference = 'Stop'

# The program files are removed with the package folder; remove what the install created outside it.
Uninstall-BinFile -Name 'antidupl'

$shortcut = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\AntiDupl.lnk"
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

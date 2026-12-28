$ErrorActionPreference = 'Stop'

$toolsDir = (Split-Path -parent $MyInvocation.MyCommand.Definition)

if (Get-Command "calibre-customize.exe" -ErrorAction SilentlyContinue) {
  $pinfo                        = New-Object System.Diagnostics.ProcessStartInfo
  $pinfo.FileName               = "calibre-customize.exe"
  $pinfo.UseShellExecute        = $false
  $pinfo.CreateNoWindow         = $true
  $pinfo.RedirectStandardOutput = $true
  $pinfo.RedirectStandardError  = $true

  $pinfo.Arguments   = '--remove-plugin=FanFicFare'
  $process           = New-Object System.Diagnostics.Process
  $process.StartInfo = $pinfo

  $null = $process.Start()
  Write-Verbose($process.StandardOutput.ReadToEnd())
} else {
  # Not an error: calibre may have been uninstalled first, and this script also runs before an
  # upgrade or uninstall of this package, which must not be blocked by it.
  Write-Warning 'calibre-customize.exe not found on PATH: the FanFicFare plugin was not removed from calibre. If calibre is still installed, remove the plugin from its Preferences > Plugins.'
}

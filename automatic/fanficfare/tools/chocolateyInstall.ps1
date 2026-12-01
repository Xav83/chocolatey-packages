$ErrorActionPreference = 'Stop'

$url64       = 'https://github.com/JimmXinu/FanFicFare/releases/download/v4.63.0/FanFicFarePlugin-v4.63.0.zip'
$checksum64  = '76bab1c2813a46a1e2838535ca5cb20987fdbdcc409d13c0dcc9d8d3254ccbe6'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'ZIP'
  url64Bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  # Downloaded to Chocolatey's temp folder, not to the package folder: calibre copies the plugin
  # into its own folder, and a zip left in 'tools' would be packed into the package by AU.
  fileFullPath   = Join-Path $env:TEMP "chocolatey\$env:ChocolateyPackageName\$env:ChocolateyPackageVersion\FanFicFarePlugin.zip"
  validExitCodes = @(0)
}

Get-ChocolateyWebFile @packageArgs

if (Get-Command "calibre-customize.exe" -ErrorAction SilentlyContinue) {
  $pinfo                        = New-Object System.Diagnostics.ProcessStartInfo
  $pinfo.FileName               = "calibre-customize.exe"
  $pinfo.UseShellExecute        = $false
  $pinfo.CreateNoWindow         = $true
  $pinfo.RedirectStandardOutput = $true
  $pinfo.RedirectStandardError  = $true

  $pinfo.Arguments   = '--add-plugin={0}' -f $packageArgs.fileFullPath
  $process           = New-Object System.Diagnostics.Process
  $process.StartInfo = $pinfo

  $null = $process.Start()
  Write-Verbose($process.StandardOutput.ReadToEnd())
} else {
  Write-Error -Message 'calibre-customize.exe not found on path' -Category ResourceUnavailable
}

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Package frozen: Gmail Desktop is deprecated upstream. It became Meru (same repository, renamed
# zoidsh/meru), which is not compatible with Gmail Desktop and needs a fresh manual install. The
# update below is kept for reference only and is never run.
$repository = 'zoidsh/meru'   # renamed from 'timche/gmail-desktop'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer (electron-builder): 'gmail-desktop-<v>-win.exe', alpha tags included
    # ('v3.0.0-alpha.35', published as '3.0.0-alpha35'). These releases are now far behind Meru's on the
    # releases page, beyond what the helper reads: this lookup returns 'ignore'.
    $release = Get-GitHubReleaseAsset -Repository $repository -TagPattern '^v\d+(\.\d+)+(-alpha\.\d+)?$' `
        -AssetPattern '^gmail-desktop-[\d.]+(-alpha\.\d+)?-win\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version -replace '-alpha\.', '-alpha' }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

# The package is frozen: don't run the update. AU uses the last line printed before 'ignore'
# as the ignore message shown in the report.
Write-Host "Frozen: Gmail Desktop is deprecated upstream (replaced by Meru)."
'ignore'

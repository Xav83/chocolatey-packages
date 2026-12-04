import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Athens is no longer maintained ("Athens is no longer maintained" on the repository, last stable
# release v2.0.0; v2.1.0 only had betas). The package stays frozen at its last version, 2.1.0,
# which installs Athens 2.0.0. The update below is kept for reference only and is never run.
$repository = 'athensresearch/athens'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer (electron-builder): 'Athens-Setup-<v>.exe' (stable releases only)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Athens-Setup-[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

# The package is frozen: don't run the update. AU uses the last line printed before 'ignore'
# as the ignore message shown in the report.
Write-Host "Frozen: Athens is no longer maintained upstream."
'ignore'

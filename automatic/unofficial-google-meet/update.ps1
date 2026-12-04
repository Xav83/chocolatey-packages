import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Upstream marks every release as a GitHub pre-release (the last one: v1.2.0, 2022). They have
# always been published as regular Chocolatey versions, so the '-pre' suffix is dropped.
$repository = 'arjun-g/google-meet-desktop'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer (electron-builder): 'Google.Meet.Setup.<v>.exe'
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Google\.Meet\.Setup\.[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version -replace '-pre$', '' }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

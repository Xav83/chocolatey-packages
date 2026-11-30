import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'Tracktion/pluginval'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Windows zip: 'pluginval_Windows.zip' (no version in the name: the version comes from the tag).
    # Beta tags such as 'v2.0.0-beta3' are accepted: they are published as Chocolatey pre-release
    # versions, so 'choco install pluginval' keeps installing the latest stable version.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^pluginval_Windows\.zip$' `
        -TagPattern '^v?\d+(\.\d+)+(-beta\d+)?$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

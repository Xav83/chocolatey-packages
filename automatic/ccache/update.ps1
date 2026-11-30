import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'ccache/ccache'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # 64-bit zip: 'ccache-<v>-windows-x86_64.zip'. ccache no longer ships a 32-bit Windows build, and
    # the 'windows-aarch64' zip must never be picked.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^ccache-[\d.]+-windows-x86_64\.zip$'
    if (!$release) { return 'ignore' }

    # Tags like 'v4.14' are published as '4.14.0', as Chocolatey normalizes versions to 3 parts.
    $version = $release.Version
    if ($version -match '^\d+\.\d+$') { $version += '.0' }

    $Latest = @{ URL64 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

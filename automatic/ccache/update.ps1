import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'ccache/ccache'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')"    = "`$1'$($Latest.Checksum64)'"
            "(^[$]urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.URLARM64)'"
            "(^[$]checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumARM64)'"
        }
     }
}

# AU only computes the checksums of URL32 / URL64: the ARM64 one comes from GitHub, or is computed here.
function global:au_BeforeUpdate { Add-MissingChecksum -Latest $Latest -Arch ARM64 }

function global:au_GetLatest {
    # 64-bit zip: 'ccache-<v>-windows-x86_64.zip'. ccache no longer ships a 32-bit Windows build.
    $release64 = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^ccache-[\d.]+-windows-x86_64\.zip$'
    if (!$release64) { return 'ignore' }

    # Native ARM64 zip from the same release: 'ccache-<v>-windows-aarch64.zip'
    $releaseArm64 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^ccache-[\d.]+-windows-aarch64\.zip$'
    if (!$releaseArm64) { return 'ignore' }

    # Tags like 'v4.14' are published as '4.14.0', as Chocolatey normalizes versions to 3 parts.
    $version = $release64.Version
    if ($version -match '^\d+\.\d+$') { $version += '.0' }

    $Latest = @{ URL64 = $release64.Url; URLARM64 = $releaseArm64.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64
    return $Latest
}

update -ChecksumFor 64

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'Blinue/Magpie'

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
    # Portable 64-bit build: 'Magpie-v<v>-x64.zip', or 'Magpie-v<v>-preview<n>-x64.zip' for a preview.
    # Previews (tags 'v0.13.0-preview02') are kept and published as Chocolatey pre-releases. Other
    # tags, such as 'onnx-preview2', are skipped. (Previews published before the move to the helper
    # are spelled '-preiew': the old script removed every 'v' of the tag.)
    $release = Get-GitHubReleaseAsset -Repository $repository -TagPattern '^v\d+(\.\d+)+(-preview\d+)?$' `
        -AssetPattern '^Magpie-v[\d.]+(-preview\d+)?-x64\.zip$'
    if (!$release) { return 'ignore' }

    # Native ARM64 build from the same release: 'Magpie-v<v>[-preview<n>]-ARM64.zip'. Every release so
    # far ships it, previews included. Required: without it the ARM64 URL would stay on an older version.
    $releaseArm64 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release.Tag) + '$') `
        -AssetPattern '^Magpie-v[\d.]+(-preview\d+)?-ARM64\.zip$'
    if (!$releaseArm64) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; URLARM64 = $releaseArm64.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64
    return $Latest
}

update -ChecksumFor 64

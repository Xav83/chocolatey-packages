import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'RareDevs/Rare'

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
    # x64 MSI: 'Rare-<v>-x86_64.msi' ('Rare-<v>.msi' up to 1.12.0). The 'Rare-<v>-arm64.msi' of the
    # same release must never be used as the x64 one (#66): it fails on x64 with error 1633.
    $release64 = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Rare-[\d.]+(-(x64|amd64|x86_64))?\.msi$'
    if (!$release64) { return 'ignore' }

    $Latest = @{ URL64 = $release64.Url; Version = $release64.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64

    # Native ARM64 MSI from the same release, installed on Windows on ARM (#57). Releases before
    # 1.12.0.13 have none: the x64 MSI is then used everywhere.
    $releaseArm64 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^Rare-[\d.]+-arm64\.msi$'
    if ($releaseArm64) {
        $Latest.URLARM64 = $releaseArm64.Url
        Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64
    } else {
        $Latest.URLARM64 = $release64.Url
        $Latest.ChecksumARM64 = $Latest.Checksum64
    }
    return $Latest
}

update -ChecksumFor 64

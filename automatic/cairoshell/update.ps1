import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'cairoshell/cairoshell'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(^[$]url32\s*=\s*)('.*')"         = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')"    = "`$1'$($Latest.Checksum32)'"
            "(^[$]checksum64\s*=\s*)('.*')"    = "`$1'$($Latest.Checksum64)'"
            "(^[$]urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.URLARM64)'"
            "(^[$]checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumARM64)'"
        }
     }
}

# AU only computes the checksums of URL32 / URL64: the ARM64 one comes from GitHub, or is computed here.
function global:au_BeforeUpdate { Add-MissingChecksum -Latest $Latest -Arch ARM64 }

function global:au_GetLatest {
    # 64-bit installer: 'CairoSetup_64bit.exe' (no version in the name: the version comes from the tag)
    $release64 = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^CairoSetup_64bit\.exe$'
    if (!$release64) { return 'ignore' }

    # 32-bit installer from the same release: 'CairoSetup_32bit.exe'
    $release32 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^CairoSetup_32bit\.exe$'
    if (!$release32) { return 'ignore' }

    # Native ARM64 installer from the same release: 'CairoSetup_ARM64.exe'. Required: without it, the
    # install script would keep an older ARM64 URL. (Every release since 0.4.317 ships it.)
    $releaseArm64 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^CairoSetup_ARM64\.exe$'
    if (!$releaseArm64) { return 'ignore' }

    $Latest = @{ URL32 = $release32.Url; URL64 = $release64.Url; URLARM64 = $releaseArm64.Url; Version = $release64.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release32 -Arch 32
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64
    return $Latest
}

update

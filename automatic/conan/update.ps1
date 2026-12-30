import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'conan-io/conan'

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
    # 64-bit installer: 'conan-<v>-windows-x86_64-installer.exe'
    $release64 = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^conan-[\d.]+-windows-x86_64-installer\.exe$'
    if (!$release64) { return 'ignore' }

    # 32-bit installer from the same release: 'conan-<v>-windows-i686-installer.exe'
    $release32 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^conan-[\d.]+-windows-i686-installer\.exe$'

    # Native ARM64 installer from the same release: 'conan-<v>-windows-arm64-installer.exe'. Required:
    # without it, the install script would keep an older ARM64 URL.
    $releaseArm64 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^conan-[\d.]+-windows-arm64-installer\.exe$'
    if (!$releaseArm64) { return 'ignore' }

    $Latest = @{ URL64 = $release64.Url; URLARM64 = $releaseArm64.Url; Version = $release64.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64
    if ($release32) {
        $Latest.URL32 = $release32.Url
        Set-ReleaseChecksum -Latest $Latest -Release $release32 -Arch 32
    } else {
        Write-Host "WARNING: Conan $($release64.Version) has no 32-bit (i686) installer: the package will be 64-bit only."
    }
    return $Latest
}

update

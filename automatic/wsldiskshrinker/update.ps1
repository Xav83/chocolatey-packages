import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Archived upstream (read-only since 2022): no new release is expected.
$repository = 'kxxt/WSLDiskShrinker'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Inno Setup installer: 'wsl-disk-shrinker-setup.exe' (no version in the name: the version comes
    # from the tag). The releases also ship portable zips ('release-net472.zip', 'release-net6.0-windows.zip').
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^wsl-disk-shrinker-setup\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

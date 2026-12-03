import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'marchellodev/sharik'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Windows installer: 'sharik_v<v>_windows.msi' (the releases also ship a portable zip, Android
    # and Linux builds)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^sharik_v[\d.]+_windows\.msi$'
    if (!$release) { return 'ignore' }

    # Tags have two parts ('v3.1'): Chocolatey publishes them with three ('3.1.0').
    $version = $release.Version -replace '^(\d+\.\d+)(?=$|-)', '$1.0'

    $Latest = @{ URL64 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

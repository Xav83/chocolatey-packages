import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'DerKoun/bsnes-hd'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Tags are 'beta_10_6', or 'beta_10_4h2' for a hotfix (older ones, such as 'beta10', are skipped).
    # Windows build: 'bsnes_hd_beta_10_6_windows.zip', not the '_windows_libretro.zip' core.
    $release = Get-GitHubReleaseAsset -Repository $repository -TagPattern '^beta_\d+(_\d+)+(h\d+)?$' `
        -AssetPattern '^bsnes_hd_beta_[\d_]+_windows\.zip$'
    if (!$release) { return 'ignore' }

    # 'beta_10_6' -> '10.6', 'beta_10_4h2' -> '10.4.2' (a hotfix release must be newer than '10.4')
    $version = $release.Version -replace '^beta_', '' -replace 'h(\d+)', '_$1' -replace '_', '.'

    $Latest = @{ URL64 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'PhantomBot/PhantomBot'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # Windows build: 'PhantomBot-<v>-win.zip' (the releases also ship Linux, macOS, ARM and
    # 'bot_only' / 'full' zips), in releases tagged 'v3.24.6.0'
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^PhantomBot-[\d.]+-win\.zip$'
    if (!$release) { return 'ignore' }

    # Tags end with '.0' ('3.24.6.0'): Chocolatey 2.x normalizes the version to '3.24.6' when
    # packing, so use that version in the nuspec too. ('3.24.5.1' is kept as is.)
    $version = $release.Version -replace '^(\d+\.\d+\.\d+)\.0(?=$|-)', '$1'

    $Latest = @{ URL32 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

update -ChecksumFor 32

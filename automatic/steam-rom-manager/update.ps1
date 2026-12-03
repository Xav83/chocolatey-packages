import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'SteamGridDB/steam-rom-manager'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer: 'Steam-ROM-Manager-Setup-<v>.exe'. Not its '.exe.blockmap', nor the MSIs,
    # the portable exe or the 'srm-cli' builds the releases also ship.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Steam-ROM-Manager-Setup-[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL32 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

update -ChecksumFor 32

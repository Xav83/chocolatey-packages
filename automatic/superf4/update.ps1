import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'stefansundin/superf4'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer: 'SuperF4-<v>.exe'. A 32-bit program that installs the 32-bit or 64-bit SuperF4
    # depending on Windows, so the package has a single URL. (The releases also ship portable zips.)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^SuperF4-[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    # Tags have two parts ('v1.4'): Chocolatey publishes them with three ('1.4.0').
    $version = $release.Version -replace '^(\d+\.\d+)(?=$|-)', '$1.0'

    $Latest = @{ URL32 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

update -ChecksumFor 32

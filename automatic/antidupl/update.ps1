import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'ermig1979/AntiDupl'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Zip of the program: 'AntiDupl.NET-<v>.zip'. Not the '.exe', which is only a self-extracting
    # archive of the same files, nor the much bigger '_SingleFilePortable' builds.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^AntiDupl\.NET-[\d.]+\.zip$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

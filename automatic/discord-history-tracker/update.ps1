import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'chylex/Discord-History-Tracker'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Windows build of the desktop app: 'win-x64.zip' (no version in the name: the version comes from
    # the tag), self-contained. Not 'portable.zip', which needs the ASP.NET Core Runtime installed.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^win-x64\.zip$'
    if (!$release) { return 'ignore' }

    # Tags like 'v47.4' are published as '47.4.0', as Chocolatey normalizes versions to 3 parts.
    $version = $release.Version
    if ($version -match '^\d+\.\d+$') { $version += '.0' }

    $Latest = @{ URL64 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# OpenProject publishes no Windows build: this package ships the source archive of each release
# (as requested in https://github.com/chocolatey-community/chocolatey-package-requests/issues/1015).
$repository = 'opf/openproject'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Source code zip GitHub generates for the tag: 'v18.0.1.zip' (the releases have no files).
    # Releases are listed by date, and patches of the previous branch (17.9.x) are often released
    # after the current one (18.0.x): AU then sees an older version and does nothing.
    $release = Get-GitHubReleaseAsset -Repository $repository -SourceArchive -AssetPattern '^v[\d.]+\.zip$'
    if (!$release) { return 'ignore' }

    return @{ URL64 = $release.Url; Version = $release.Version }
}

update -ChecksumFor 64

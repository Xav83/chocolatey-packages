import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Archived upstream (read-only since 2024): no new release is expected.
$repository = 'xan105/Achievement-Watcher'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # Inno Setup installer: 'Achievement.Watcher.Setup.exe' (no version in the name: the version
    # comes from the tag, e.g. '1.6.8').
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Achievement\.Watcher\.Setup\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL32 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

update -ChecksumFor 32

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'emoacht/Monitorian'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Installer: 'MonitorianInstaller<digits>.zip' (an MSI in a zip), in releases tagged
    # '4.16.15-Installer'. '-Installer' isn't part of the version.
    $release = Get-GitHubReleaseAsset -Repository $repository `
        -TagPattern '^\d+(\.\d+)+-Installer$' -TagSuffix '-Installer' `
        -AssetPattern '^MonitorianInstaller\d+\.zip$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = '2fast-team/2fast'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Zip with the msixbundle and its Install.ps1: 'Project2FA.UWP_<v>_StoreInstaller.zip' for
    # releases, 'Project2FA.UWP_<v>_RC2.zip', '..._Preview1.zip'... for pre-releases.
    # Preview and RC tags ('v1.5.2-preview1', 'v1.5.2-rc2') are accepted: they are published as
    # Chocolatey pre-release versions, so 'choco install 2fast' keeps installing the latest release.
    # (Versions published before the move to the helper are spelled '-preiew': the old script
    # removed every 'v' of the tag.)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Project2FA\.UWP_[\d.]+_\w+\.zip$' `
        -TagPattern '^v?\d+(\.\d+)+(-(preview|rc)\d*)?$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

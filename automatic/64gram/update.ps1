import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'TDesktop-x64/tdesktop'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Inno Setup installer: '64Gram-x64.<v>.exe' since 1.2.8, '64Gram-setup-x64.<v>.exe' before.
    # Not '64Gram_<v>_x64.zip', the portable version.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^64Gram-(setup-)?x64[.-]v?[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

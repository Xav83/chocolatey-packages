import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'Hopsan/hopsan'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Installer bundling the compiler: 'Hopsan-<v>-win64-with_compiler-installer.exe'. The default
    # tag pattern skips the other tags, such as 'v2.24.1-flathub' or 'v2.23.1h'.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Hopsan-[\d.]+-win64-with_compiler-installer\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

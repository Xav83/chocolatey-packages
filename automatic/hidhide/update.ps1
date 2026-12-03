import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# The repository moved from ViGEm/HidHide: use the new name, the helper matches it in the links.
$repository = 'nefarius/HidHide'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # 64-bit installer: 'HidHide_<v>_x64.exe', in releases tagged 'v1.5.230.0'
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^HidHide_[\d.]+_x64\.exe$'
    if (!$release) { return 'ignore' }

    # Tags end with '.0' ('1.5.230.0'): Chocolatey 2.x normalizes the version to '1.5.230' when
    # packing, so use that version in the nuspec too.
    $version = $release.Version -replace '^(\d+\.\d+\.\d+)\.0(?=$|-)', '$1'

    $Latest = @{ URL64 = $release.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

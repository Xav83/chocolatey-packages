import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

$repository = 'mgba-emu/mgba'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # 64-bit installer: 'mGBA-<v>-win64-installer.exe' (not the '-win64.7z' portable build)
    $release64 = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^mGBA-[\d.]+-win64-installer\.exe$'
    if (!$release64) { return 'ignore' }

    # 32-bit installer from the same release: 'mGBA-<v>-win32-installer.exe'
    $release32 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^mGBA-[\d.]+-win32-installer\.exe$'
    if (!$release32) { return 'ignore' }

    $Latest = @{ URL32 = $release32.Url; URL64 = $release64.Url; Version = $release64.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release32 -Arch 32
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    return $Latest
}

update

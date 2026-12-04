import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# This package follows HakuNeko's nightly builds, released on GitHub as pre-releases tagged
# 'nightly-<date>' (the last one: 'nightly-20200705.1', HakuNeko 8.3.4). They are published as
# regular Chocolatey versions, as before: the package itself is the 'nightly' one.
$repository = 'manga-download/hakuneko'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Installers: 'hakuneko-desktop_<v>_windows-setup_amd64.exe' and '..._i386.exe'
    $release64 = Get-GitHubReleaseAsset -Repository $repository -TagPattern '^nightly-\d+(\.\d+)?$' `
        -AssetPattern '^hakuneko-desktop_[\d.]+_windows-setup_amd64\.exe$'
    if (!$release64) { return 'ignore' }

    $release32 = Get-GitHubReleaseAsset -Repository $repository -MaxReleases 1 `
        -TagPattern ('^' + [regex]::Escape($release64.Tag) + '$') `
        -AssetPattern '^hakuneko-desktop_[\d.]+_windows-setup_i386\.exe$'
    if (!$release32) { return 'ignore' }

    # The tag has no version: it comes from the installer's name ('hakuneko-desktop_8.3.4_...' -> '8.3.4').
    $version = ($release64.Url -split '/')[-1] -replace '^hakuneko-desktop_([\d.]+)_.*$', '$1'

    $Latest = @{ URL32 = $release32.Url; URL64 = $release64.Url; Version = $version }
    Set-ReleaseChecksum -Latest $Latest -Release $release32 -Arch 32
    Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    return $Latest
}

update

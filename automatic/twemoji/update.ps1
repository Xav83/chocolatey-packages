import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# The repository moved from eosrei/twemoji-color-font: use the new name, the helper matches it in the links.
$repository = '13rac1/twemoji-color-font'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # Windows build of the font: 'TwitterColorEmoji-SVGinOT-Win-<v>.zip' (a font: one build for all
    # architectures, so the package only has a 32-bit URL)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^TwitterColorEmoji-SVGinOT-Win-[\d.]+\.zip$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL32 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

update -ChecksumFor 32

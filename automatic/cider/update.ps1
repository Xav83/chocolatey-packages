import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Package frozen: Cider 1 is archived (final release v1.6.3) and its releases have been removed
# from GitHub (the installer download returns 404). Cider 2 is closed-source and sold on itch.io /
# Microsoft Store, so it cannot be packaged automatically. The update below is kept for reference
# only and is never run.
$repository = 'ciderapp/Cider'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url32\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(^[$]checksum32\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer (electron-builder): 'Cider-Setup-<v>.exe'
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Cider-Setup-[\d.]+\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL32 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 32
    return $Latest
}

# The package is frozen: don't run the update. AU uses the last line printed before 'ignore'
# as the ignore message shown in the report.
Write-Host "Frozen: Cider 1 is archived and its installer was removed; Cider 2 is closed-source."
'ignore'

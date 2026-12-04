import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# GlosSI is no longer maintained: the repository was archived by its author in Nov 2025
# (https://github.com/Alia5/GlosSI). The package stays frozen at 0.0.8.1, the last release with a
# 'GlosSI-<v>.zip' asset (later ones ship an installer and a git-describe-named snapshot zip). The
# update below is kept for reference only and is never run.
$repository = 'Alia5/GlosSI'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # Portable zip: 'GlosSI-<v>.zip' (tags have no 'v' prefix)

    # 0.0.8.1 is marked as a GitHub pre-release but was published as a regular version: no '-pre'.
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^GlosSI-[\d.]+\.zip$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version -replace '-pre$', '' }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

# The package is frozen: don't run the update. AU uses the last line printed before 'ignore'
# as the ignore message shown in the report.
Write-Host "Frozen: GlosSI is no longer maintained (repository archived in Nov 2025)."
'ignore'

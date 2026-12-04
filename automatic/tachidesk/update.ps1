import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Package frozen: replaced by the 'tachidesk-jui' package (same app) since October 2022. The update
# below is kept for reference only and is never run.
$repository = 'Suwayomi/Suwayomi-JUI'   # renamed from 'Suwayomi/Tachidesk-JUI'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # MSI: 'Tachidesk-JUI-windows-x64-<v>.msi' (renamed 'Suwayomi-JUI-...' from v1.3.3)
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^Tachidesk-JUI-windows-x64-[\d.]+\.msi$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

# The package is frozen: don't run the update. AU uses the last line printed before 'ignore'
# as the ignore message shown in the report.
Write-Host "Frozen: replaced by the 'tachidesk-jui' package."
'ignore'

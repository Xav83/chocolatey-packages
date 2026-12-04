import-module chocolatey-au
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

# Successor of google-chat-electron (archived), packaged here as 'unofficial-Google-Chat-Electron'.
$repository = 'ankurk91/google-chat-tauri'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(^[$]url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(^[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
     }
}

function global:au_GetLatest {
    # NSIS installer (Tauri, per-machine): 'google-chat-tauri_<v>_windows-x64_setup.exe'
    $release = Get-GitHubReleaseAsset -Repository $repository -AssetPattern '^google-chat-tauri_[\d.]+_windows-x64_setup\.exe$'
    if (!$release) { return 'ignore' }

    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
    return $Latest
}

update -ChecksumFor 64

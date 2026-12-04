# Operations

Scripts used by the packages, by CI and by the Git pre-commit hook.

| Script | Used by | What it does |
| --- | --- | --- |
| `Get-GitHubReleaseAsset.ps1` | `automatic/*/update.ps1` | Shared helper to find the latest GitHub release of a package (see below). |
| `Format-Files.ps1` | pre-commit hook, `lint.yml` | Applies (`-Fix`) or checks (`-Check`) the `.editorconfig` rules: encoding, line endings, trailing whitespace, final newline. |
| `test_nuspecs.py` | pre-commit hook, `lint.yml` | Validates the nuspecs (required fields, id = folder name, normalized version, `packageSourceUrl`, dependencies, files, a copyright holder instead of a licence name) and checks that the package table of `README.md` lists every package. |
| `test_package_scripts.py` | pre-commit hook, `lint.yml` | Checks that every `au_SearchReplace` pattern of `update.ps1` matches its target file. |

## Shared helper for AU update scripts

`Get-GitHubReleaseAsset.ps1` finds the newest GitHub release with a real version tag (skipping placeholders such as `v4.x.x`, nightlies and release candidates) that ships an asset matching a pattern. Usage from `automatic/<package>/update.ps1`:

```powershell
. "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

function global:au_GetLatest {
    $release = Get-GitHubReleaseAsset -Repository 'owner/name' -AssetPattern '^App-Setup-x64\.exe$'
    if (!$release) { return 'ignore' }
    $Latest = @{ URL64 = $release.Url; Version = $release.Version }
    Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64   # use GitHub's SHA256 digest when available
    return $Latest
}
```

`Set-ReleaseChecksum` copies the SHA256 digest GitHub shows for the asset into `$Latest`, so AU can verify the download against it. Assets without a digest are downloaded and checksummed by AU as before.

Releases flagged as **pre-releases** on GitHub are published as Chocolatey pre-releases, so `choco install` keeps installing the latest stable version (only `--pre` gets them):

- When the tag is a plain version (`v0.4.198`), `-pre` is appended: `0.4.198-pre`. Use `-PrereleaseLabel` to change the suffix (letters and digits only).
- When the tag already has a suffix (`v2.0.0-beta3`, accepted through `-TagPattern`), the version is kept as is.
- The result's `Prerelease` field is `$true` in both cases. Pass `-SkipPrerelease` to ignore pre-releases and get the newest stable release instead.

When every tag ends with text that isn't part of the version, such as `4.16.15-Installer`, pass it as `-TagSuffix '-Installer'` (along with a `-TagPattern` that accepts it): it's removed from the version, which is then `4.16.15` and not a pre-release.

For a project whose releases ship no files, `-SourceArchive` matches `-AssetPattern` against the source code archives GitHub generates for the tag (`v18.0.1.zip`, `v18.0.1.tar.gz`) instead (see `automatic/openproject`).

The helper only sees the first page of releases (the 10 newest), so `-MaxReleases` above 10 has no effect.

### Native ARM64 builds

Chocolatey's install helpers only take a 32-bit and a 64-bit URL: on Windows on ARM, they install the x64 build, which runs emulated. When upstream ships an ARM64 build, the package installs it instead (see `automatic/ccache`):

- `update.ps1`:
  - gets the ARM64 asset of the same release with a second `Get-GitHubReleaseAsset` call (as for a 32-bit asset), and fills `URLARM64`;
  - fills `ChecksumARM64` with `Set-ReleaseChecksum -Arch ARM64`;
  - adds `$urlArm64` / `$checksumArm64` to `au_SearchReplace`;
  - defines `function global:au_BeforeUpdate { Add-MissingChecksum -Latest $Latest -Arch ARM64 }`. AU only computes the checksums of `URL32` and `URL64`, so this downloads the ARM64 file to compute its checksum when GitHub shows no digest, and only when the package is updated.
- `tools/chocolateyInstall.ps1` carries `$urlArm64` and `$checksumArm64`, and uses them in place of `$url64` and `$checksum64` when Windows runs on ARM64:

  ```powershell
  $osArch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment').PROCESSOR_ARCHITECTURE
  if ($osArch -eq 'ARM64') {
    Write-Host 'Windows on ARM: installing the native ARM64 build.'
    $url64      = $urlArm64
    $checksum64 = $checksumArm64
  }
  ```

  Windows' architecture is read from the registry: `$env:PROCESSOR_ARCHITECTURE` says `AMD64` when PowerShell itself runs emulated. The check is in the install script rather than in `ops/`, which isn't part of the packages.

Chocolatey's package verifier only tests on x64: test the ARM64 path on a Windows on ARM machine, or at least with the check forced to `ARM64` in a test copy of the package.

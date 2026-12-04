# Shared helper for AU update scripts (automatic/<package>/update.ps1).
# Dot-source it from an update script:
#   . "$PSScriptRoot\..\..\ops\Get-GitHubReleaseAsset.ps1"

function global:Get-GitHubReleaseAsset {
    <#
    .SYNOPSIS
        Finds the newest GitHub release that has a real version tag and an asset matching a pattern.

    .DESCRIPTION
        Reads the releases page of a GitHub repository (newest first) and checks up to
        MaxReleases releases. Releases whose tag does not match TagPattern (placeholders
        such as 'v4.x.x', nightlies, release candidates...) are skipped, and so are
        releases that do not ship an asset matching AssetPattern (yet).

        Returns a hashtable @{ Version; Url; Tag; Prerelease; Checksum; ChecksumType } for the first
        match, or $null. Checksum is the SHA256 digest GitHub shows for the asset (assets uploaded
        since mid-2025 have one); it is empty when GitHub has no digest, in which case AU computes the
        checksum by downloading the file, as usual. Pass the result to Set-ReleaseChecksum to use it.

        Releases flagged as pre-releases on GitHub are returned as Chocolatey pre-releases: when the
        tag has no suffix of its own ('v0.4.198'), '-<PrereleaseLabel>' is appended to the version
        ('0.4.198-pre'), so 'choco install' keeps installing the latest stable version. A tag that
        already has a suffix ('v2.0.0-beta3') is kept as is. Prerelease is $true in both cases.
        Pass -SkipPrerelease to ignore pre-releases and get the newest stable release instead.

    .EXAMPLE
        $release = Get-GitHubReleaseAsset -Repository 'setvisible/ArrowDL' -AssetPattern '^ArrowDL_x64_Setup\.exe$'
        if (!$release) { return 'ignore' }
        $Latest = @{ URL64 = $release.Url; Version = $release.Version }
        Set-ReleaseChecksum -Latest $Latest -Release $release -Arch 64
        return $Latest
    #>
    param(
        # Repository as 'owner/name'.
        [Parameter(Mandatory = $true)] [string] $Repository,

        # Regex matched against the asset file name (not the full URL).
        [Parameter(Mandatory = $true)] [string] $AssetPattern,

        # Regex a tag must match to be considered a release. Default: plain versions such as 'v1.2.3' or '1.2'.
        [string] $TagPattern = '^v?\d+(\.\d+)+$',

        # Text that ends every tag but isn't part of the version, removed from it: with tags such as
        # '4.16.15-Installer', -TagSuffix '-Installer' gives the version '4.16.15' instead of the
        # pre-release version '4.16.15-Installer'. TagPattern still applies to the whole tag.
        [string] $TagSuffix = '',

        # Maximum number of releases to inspect, newest first.
        [int] $MaxReleases = 10,

        # Ignore the releases flagged as pre-releases on GitHub, and those whose version has a suffix.
        [switch] $SkipPrerelease,

        # Match AssetPattern against the source code archives GitHub generates for the tag
        # ('v18.0.1.zip', 'v18.0.1.tar.gz') instead of the files uploaded to the release. They have
        # no GitHub digest: AU computes their checksum.
        [switch] $SourceArchive,

        # Suffix added to the version of a GitHub pre-release whose tag has none ('0.4.198' -> '0.4.198-pre').
        # Must be alphanumeric (SemVer 1, as Chocolatey expects).
        [ValidatePattern('^[A-Za-z][A-Za-z0-9]*$')] [string] $PrereleaseLabel = 'pre'
    )

    $releases_url = "https://github.com/$Repository/releases"
    $releases_page = Invoke-WebRequest -Uri $releases_url -UseBasicParsing

    $tag_prefix = "/$Repository/releases/tag/"
    $tags = @()
    $tag_hrefs = @{}
    foreach ($href in $releases_page.Links.Href) {
        if (!$href -or !$href.StartsWith($tag_prefix, [StringComparison]::OrdinalIgnoreCase)) { continue }
        $tag = [Uri]::UnescapeDataString($href.Substring($tag_prefix.Length))
        if (($tag -match $TagPattern) -and ($tags -notcontains $tag)) { $tags += $tag; $tag_hrefs[$tag] = $href }
    }

    foreach ($tag in ($tags | Select-Object -First $MaxReleases)) {
        $version = $tag -replace '^v', ''
        if ($TagSuffix -and $version.EndsWith($TagSuffix, [StringComparison]::OrdinalIgnoreCase)) {
            $version = $version.Substring(0, $version.Length - $TagSuffix.Length)
        }
        $github_prerelease = Test-GitHubPrerelease -Html $releases_page.Content -Href $tag_hrefs[$tag]
        $prerelease = $github_prerelease -or ($version -match '-')
        if ($prerelease -and $SkipPrerelease) {
            Write-Host "Skipping $Repository $tag`: pre-release (-SkipPrerelease)."
            continue
        }
        if ($github_prerelease -and ($version -notmatch '-')) { $version += "-$PrereleaseLabel" }

        $assets_url = "https://github.com/$Repository/releases/expanded_assets/$([Uri]::EscapeDataString($tag))"
        $assets_page = Invoke-WebRequest -Uri $assets_url -UseBasicParsing

        $link_pattern = if ($SourceArchive) { '/archive/refs/tags/' } else { '/releases/download/' }
        foreach ($href in $assets_page.Links.Href) {
            if (!$href -or ($href -notmatch $link_pattern)) { continue }
            $file_name = $href -split '/' | Select-Object -Last 1
            if ($file_name -match $AssetPattern) {
                $url = if ($href.StartsWith('http')) { $href } else { 'https://github.com' + $href }
                $checksum = Get-GitHubAssetDigest -Html $assets_page.Content -Href $href
                return @{
                    Version      = $version
                    Url          = $url
                    Tag          = $tag
                    Prerelease   = $prerelease
                    Checksum     = $checksum
                    ChecksumType = $(if ($checksum) { 'sha256' } else { '' })
                }
            }
        }
    }

    # The releases page lists the 10 newest releases only, so at most 10 are checked.
    $checked = @($tags | Select-Object -First $MaxReleases).Count
    Write-Host "WARNING: No release of $Repository with a tag matching '$TagPattern' and an asset matching '$AssetPattern' among the $checked release(s) checked (newest first, first page of releases only)."
    return $null
}

function global:Test-GitHubPrerelease {
    <#
    .SYNOPSIS
        Tells whether a release is flagged as a pre-release on a GitHub releases page.
    .DESCRIPTION
        On the releases page, GitHub shows a 'Pre-release' label right after the release title,
        which links to the tag. Looks for that label between the release's tag link and the next
        link to another tag. Only GitHub's label markup is matched, not text from the release notes.
    #>
    param([string] $Html, [string] $Href)

    if (!$Html -or !$Href) { return $false }
    $links = [regex]::Matches($Html, 'href="([^"]*/releases/tag/[^"]+)"')
    $start = -1
    $end = $Html.Length
    foreach ($link in $links) {
        $value = $link.Groups[1].Value
        if ($start -lt 0) {
            if ($value -eq $Href) { $start = $link.Index }
        } elseif ($value -ne $Href) {
            $end = $link.Index
            break
        }
    }
    if ($start -lt 0) { return $false }

    $section = $Html.Substring($start, $end - $start)
    return $section -match 'class="Label Label--warning[^"]*">\s*Pre-release\s*</span>'
}

function global:Get-GitHubAssetDigest {
    <#
    .SYNOPSIS
        Returns the SHA256 digest GitHub shows next to an asset on a release's asset list, or ''.
    .DESCRIPTION
        Looks for 'sha256:<64 hex digits>' in the list item (<li>) that contains the asset's link.
    #>
    param([string] $Html, [string] $Href)

    if (!$Html -or !$Href) { return '' }
    $index = $Html.IndexOf($Href)
    if ($index -lt 0) { return '' }

    $start = $Html.LastIndexOf('<li', $index)
    $end = $Html.IndexOf('</li>', $index)
    if ($start -lt 0) { $start = 0 }
    if ($end -lt 0) { $end = $Html.Length }

    $item = $Html.Substring($start, $end - $start)
    if ($item -match 'sha256:([0-9a-fA-F]{64})') { return $Matches[1].ToLower() }
    return ''
}

function global:Set-ReleaseChecksum {
    <#
    .SYNOPSIS
        Copies the GitHub digest of a release asset into AU's $Latest, for the given architecture.
    .DESCRIPTION
        When the digest is known, AU can use it instead of downloading the file to compute the
        checksum. When it is not, $Latest is left unchanged and AU computes the checksum itself.
    .EXAMPLE
        Set-ReleaseChecksum -Latest $Latest -Release $release64 -Arch 64
    .EXAMPLE
        Set-ReleaseChecksum -Latest $Latest -Release $releaseArm64 -Arch ARM64   # ChecksumARM64
    #>
    param(
        [Parameter(Mandatory = $true)] [hashtable] $Latest,
        $Release,
        [ValidateSet('32', '64', 'ARM64')] [string] $Arch = '64'
    )

    if ($Release -and $Release.Checksum) {
        $Latest["Checksum$Arch"]     = $Release.Checksum
        $Latest["ChecksumType$Arch"] = $Release.ChecksumType
    }
}

function global:Add-MissingChecksum {
    <#
    .SYNOPSIS
        Computes the checksum of a URL that AU doesn't handle, when GitHub showed no digest for it.
    .DESCRIPTION
        AU only computes the checksums of URL32 and URL64. For another URL, such as URLARM64, call
        this from au_BeforeUpdate: it runs only when the package is updated, so the file is only
        downloaded then. Does nothing when the URL is missing or its checksum already known.
    .EXAMPLE
        function global:au_BeforeUpdate { Add-MissingChecksum -Latest $Latest -Arch ARM64 }
    #>
    param(
        [Parameter(Mandatory = $true)] [hashtable] $Latest,
        [ValidateSet('ARM64')] [string] $Arch = 'ARM64'
    )

    $url = $Latest["URL$Arch"]
    if (!$url -or $Latest["Checksum$Arch"]) { return }
    Write-Host "Computing the checksum of $url (no GitHub digest)"
    $Latest["Checksum$Arch"]     = Get-RemoteChecksum $url -Algorithm sha256
    $Latest["ChecksumType$Arch"] = 'sha256'
}

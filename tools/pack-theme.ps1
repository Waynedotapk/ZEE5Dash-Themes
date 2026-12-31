param(
    [Parameter(Mandatory=$false, Position=0)]
    [string]$Slug = "",
    [switch]$RebuildIndexOnly,
    [switch]$AdbPush,
    [switch]$HotPush,
    [string]$PhoneHost = "127.0.0.1",
    [int]$PhonePort = 9888,
    [string]$RepoSlug = "Waynedotapk/ZEE5Dash-Themes",
    [string]$Branch = "main"
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repoRoot = Split-Path -Parent $PSScriptRoot
$themesRoot = Join-Path $repoRoot 'themes'
$packagesDir = Join-Path $repoRoot 'packages'
$distDir = Join-Path $repoRoot 'dist'
$adb = 'C:\Users\misit\.gemini\antigravity\brain\8c539b30-6fd5-4bac-8cc3-4359f944c0d2\scratch\toolchain\android-sdk\platform-tools\adb.exe'
if (-not (Test-Path $adb)) { $adb = 'adb' }

New-Item -ItemType Directory -Force -Path $packagesDir, $distDir | Out-Null

function Get-Sha256Hex([string]$path) {
    return (Get-FileHash -Path $path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Rebuild-RegistryIndex {
    $commitSha = ""
    try {
        Push-Location $repoRoot
        $commitSha = (git rev-parse HEAD 2>$null)
        if ($commitSha) { $commitSha = $commitSha.Trim() }
    } catch {} finally { Pop-Location }

    $entries = @()
    Get-ChildItem $themesRoot -Directory | Sort-Object Name | ForEach-Object {
        $dir = $_
        $manifestPath = Join-Path $dir.FullName 'theme.json'
        if (-not (Test-Path $manifestPath)) { return }
        $m = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $files = @()
        $totalSize = 0
        Get-ChildItem $dir.FullName -File | Sort-Object Name | ForEach-Object {
            $sha = Get-Sha256Hex $_.FullName
            $totalSize += $_.Length
            $files += [ordered]@{
                path   = $_.Name
                sha256 = $sha
                size   = [int]$_.Length
            }
        }
        $previewRel = $null
        foreach ($cand in @('preview.jpg','preview.jpeg','preview.png','preview.webp')) {
            if (Test-Path (Join-Path $dir.FullName $cand)) { $previewRel = $cand; break }
        }
        $entries += [ordered]@{
            installId        = "hot.waynedotapk.$($m.id)"
            id               = $m.id
            name             = $m.name
            shortTag         = $m.shortTag
            subtitle         = $m.subtitle
            description      = if ($m.description) { $m.description } else { $m.subtitle }
            author           = $m.author
            license          = if ($m.license) { $m.license } else { "GPL-3.0-only" }
            version          = $m.version
            minAppVersion    = if ($m.minAppVersion) { $m.minAppVersion } else { "1.8.16" }
            appearance       = if ($m.appearance) { $m.appearance } else { "dark" }
            brands           = if ($m.brands) { @($m.brands) } else { @("all") }
            screens          = if ($m.screens) { @($m.screens) } else { @("all") }
            tags             = if ($m.tags) { @($m.tags) } else { @() }
            repo             = "https://github.com/$RepoSlug"
            subpath          = "themes/$($dir.Name)"
            mirrors          = @()
            ref              = $Branch
            commitSha        = ""
            entryFile        = $m.entryFile
            entry            = $m.entry
            nitroEntry       = $m.nitroEntry
            previewPath      = $previewRel
            packageSizeBytes = [int]$totalSize
            capabilities     = $m.capabilities
            files            = $files
        }
    }

    $indexObj = [ordered]@{
        schemaVersion = 1
        generatedAt   = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        registryRepo  = $RepoSlug
        themes        = $entries
    }
    $indexPath = Join-Path $distDir 'index.v1.json'
    $json = $indexObj | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($indexPath, $json, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Updated $indexPath ($($entries.Count) theme(s))"
}

if (-not $RebuildIndexOnly) {
    if ([string]::IsNullOrWhiteSpace($Slug)) {
        throw "Usage: .\tools\pack-theme.ps1 <slug> [-AdbPush] [-HotPush]  OR  .\tools\pack-theme.ps1 -RebuildIndexOnly"
    }
    $themeDir = Join-Path $themesRoot $Slug
    $manifestPath = Join-Path $themeDir 'theme.json'
    if (-not (Test-Path $manifestPath)) {
        throw "Theme not found: $manifestPath"
    }
    $m = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $ndName = "$($m.id)-v$($m.version).nd"
    $ndPath = Join-Path $packagesDir $ndName
    if (Test-Path $ndPath) { Remove-Item -Force $ndPath }

    $zip = [System.IO.Compression.ZipFile]::Open($ndPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        Get-ChildItem $themeDir -File | Sort-Object Name | ForEach-Object {
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip, $_.FullName, $_.Name, [System.IO.Compression.CompressionLevel]::Optimal
            ) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }
    $szKb = [math]::Round((Get-Item $ndPath).Length / 1024.0, 1)
    Write-Host "Packed .nd theme: $ndPath ($szKb KB)"

    if ($AdbPush) {
        & $adb shell mkdir -p /sdcard/Download/ZEE5Dash-Themes | Out-Null
        & $adb push $ndPath "/sdcard/Download/ZEE5Dash-Themes/$ndName"
        Write-Host "Pushed to phone: /sdcard/Download/ZEE5Dash-Themes/$ndName (tap in Files or Theme Gallery '+ 导入')"
    }

    if ($HotPush) {
        if ($PhoneHost -eq '127.0.0.1' -or $PhoneHost -eq 'localhost') {
            & $adb forward "tcp:$PhonePort" "tcp:$PhonePort" | Out-Null
        }
        $uri = "http://${PhoneHost}:${PhonePort}/api/import-theme?name=$([uri]::EscapeDataString($ndName))"
        $bytes = [System.IO.File]::ReadAllBytes($ndPath)
        Write-Host "Hot-pushing $ndName ($szKb KB) -> $uri ..."
        $resp = Invoke-RestMethod -Uri $uri -Method Post -Body $bytes -ContentType 'application/octet-stream' -TimeoutSec 15
        Write-Host ("HOT-RELOAD RESPONSE: " + ($resp | ConvertTo-Json -Compress))
    }
}

Rebuild-RegistryIndex

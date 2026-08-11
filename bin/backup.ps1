<#
.SYNOPSIS
    PowerShell Backup Script for Windows Environments.
    Creates compressed zip archives with site URL/domain and date prefix.
    Output destination: .\backup\

.EXAMPLE
    .\bin\backup.ps1 -Target pages
    .\bin\backup.ps1 -Target full
#>

param (
    [Parameter(Mandatory=$false)]
    [ValidateSet("pages", "config", "both", "user", "full")]
    [string]$Target
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ProjectRoot = Resolve-Path "$ScriptDir\.."

$EnvFile = "$ProjectRoot\.env.deploy"

$SiteDomain = "personal-cv-site"
$LocalBackupDir = ".\backup"

if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $key, $value = $line.Split("=", 2)
            if ($key.Trim() -eq "SITE_URL_OR_DOMAIN") { $SiteDomain = $value.Trim() }
            if ($key.Trim() -eq "LOCAL_BACKUP_DIR") { $LocalBackupDir = $value.Trim() }
        }
    }
}

# Clean domain prefix for safe filename
$DomainPrefix = $SiteDomain -replace "^https?://", "" -replace "/", "" -replace "[^a-zA-Z0-9.-]", "-"

$BackupDestDir = Join-Path $ProjectRoot $LocalBackupDir
if (-not (Test-Path $BackupDestDir)) {
    New-Item -ItemType Directory -Path $BackupDestDir | Out-Null
}

if ([string]::IsNullOrWhiteSpace($Target)) {
    Write-Host "=======================================================================" -ForegroundColor Cyan
    Write-Host "                 GRAV CMS LOCAL BACKUP UTILITY (POWERSHELL)            " -ForegroundColor Cyan
    Write-Host "=======================================================================" -ForegroundColor Cyan
    Write-Host "Select component to back up into [$BackupDestDir]:"
    Write-Host "  1) pages       - Backup user/pages/"
    Write-Host "  2) config      - Backup user/config/"
    Write-Host "  3) both        - Backup user/pages/ AND user/config/"
    Write-Host "  4) user        - Backup complete user/ directory"
    Write-Host "  5) full        - Backup complete Grav project"
    Write-Host "  6) cancel      - Exit without backing up"
    Write-Host "=======================================================================" -ForegroundColor Cyan
    $choice = Read-Host "Enter choice [1-6] (or name: pages|config|both|user|full)"

    switch ($choice) {
        "1" { $Target = "pages" }
        "pages" { $Target = "pages" }
        "2" { $Target = "config" }
        "config" { $Target = "config" }
        "3" { $Target = "both" }
        "both" { $Target = "both" }
        "4" { $Target = "user" }
        "user" { $Target = "user" }
        "5" { $Target = "full" }
        "full" { $Target = "full" }
        Default { Write-Host "Cancelled backup."; exit 0 }
    }
}

$DateStamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$ArchiveName = "${DomainPrefix}_${DateStamp}_${Target}.zip"
$ArchivePath = Join-Path $BackupDestDir $ArchiveName

Write-Host "`n📦 Starting Local Backup Process..." -ForegroundColor Green
Write-Host "Domain Prefix: $DomainPrefix"
Write-Host "Date Stamp:    $DateStamp"
Write-Host "Target Type:   $Target"
Write-Host "Output Path:   $ArchivePath`n"

Set-Location $ProjectRoot

$ItemsToCompress = @()

switch ($Target) {
    "pages"  { $ItemsToCompress += "user\pages" }
    "config" { $ItemsToCompress += "user\config" }
    "both"   { $ItemsToCompress += "user\pages", "user\config" }
    "user"   { $ItemsToCompress += "user" }
    "full"   { $ItemsToCompress += "." }
}

Compress-Archive -Path $ItemsToCompress -DestinationPath $ArchivePath -Force

$ArchiveSize = (Get-Item $ArchivePath).Length / 1MB

Write-Host "=======================================================================" -ForegroundColor Cyan
Write-Host "✅ Backup successfully created!" -ForegroundColor Green
Write-Host "📁 Archive File: $ArchivePath"
Write-Host ("📊 Archive Size: {0:N2} MB" -f $ArchiveSize)
Write-Host "=======================================================================" -ForegroundColor Cyan

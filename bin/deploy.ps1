<#
.SYNOPSIS
    PowerShell Deployment Script for Windows Environments.
    Deploys selected Grav directories from local production to remote destination using rsync or FTP.
    Reads configuration settings from .env.deploy.

.EXAMPLE
    .\bin\deploy.ps1 -Target pages
    .\bin\deploy.ps1 -Target both
#>

param (
    [Parameter(Mandatory=$false)]
    [ValidateSet("pages", "config", "both", "user")]
    [string]$Target
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ProjectRoot = Resolve-Path "$ScriptDir\.."

$EnvFile = "$ProjectRoot\.env.deploy"

if (-not (Test-Path $EnvFile)) {
    Write-Host "❌ Error: Configuration file '.env.deploy' not found at $EnvFile" -ForegroundColor Red
    Write-Host "💡 Please copy '.env.deploy.example' to '.env.deploy' and set your credentials." -ForegroundColor Yellow
    exit 1
}

# Parse .env.deploy file
$EnvConfig = @{}
Get-Content $EnvFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
        $key, $value = $line.Split("=", 2)
        $EnvConfig[$key.Trim()] = $value.Trim()
    }
}

$DeployMethod = if ($EnvConfig.ContainsKey("DEPLOY_METHOD")) { $EnvConfig["DEPLOY_METHOD"] } else { "rsync" }
$DeployHost = $EnvConfig["DEPLOY_HOST"]
$DeployPort = if ($EnvConfig.ContainsKey("DEPLOY_PORT")) { $EnvConfig["DEPLOY_PORT"] } else { "22" }
$DeployUser = $EnvConfig["DEPLOY_USER"]
$DeployPassword = $EnvConfig["DEPLOY_PASSWORD"]
$DeployKeyPath = $EnvConfig["DEPLOY_KEY_PATH"]
$DeployRemotePath = $EnvConfig["DEPLOY_REMOTE_PATH"]

if ([string]::IsNullOrWhiteSpace($DeployHost) -or [string]::IsNullOrWhiteSpace($DeployUser) -or [string]::IsNullOrWhiteSpace($DeployRemotePath)) {
    Write-Host "❌ Error: Missing required variables (DEPLOY_HOST, DEPLOY_USER, DEPLOY_REMOTE_PATH) in .env.deploy" -ForegroundColor Red
    exit 1
}

# Prompt interactively if Target parameter not supplied
if ([string]::IsNullOrWhiteSpace($Target)) {
    Write-Host "=======================================================================" -ForegroundColor Cyan
    Write-Host "                 GRAV CMS DEPLOYMENT UTILITY (POWERSHELL)              " -ForegroundColor Cyan
    Write-Host "=======================================================================" -ForegroundColor Cyan
    Write-Host "Select component to deploy to [$DeployHost:$DeployRemotePath]:"
    Write-Host "  1) pages       - Deploy user/pages/"
    Write-Host "  2) config      - Deploy user/config/"
    Write-Host "  3) both        - Deploy user/pages/ AND user/config/"
    Write-Host "  4) user        - Deploy complete user/ directory"
    Write-Host "  5) cancel      - Exit without deploying"
    Write-Host "=======================================================================" -ForegroundColor Cyan
    $choice = Read-Host "Enter choice [1-5] (or name: pages|config|both|user)"

    switch ($choice) {
        "1" { $Target = "pages" }
        "pages" { $Target = "pages" }
        "2" { $Target = "config" }
        "config" { $Target = "config" }
        "3" { $Target = "both" }
        "both" { $Target = "both" }
        "4" { $Target = "user" }
        "user" { $Target = "user" }
        Default { Write-Host "Cancelled deployment."; exit 0 }
    }
}

$LocalPaths = @()
$RemoteTargets = @()

$CleanRemote = $DeployRemotePath.TrimEnd('/')

switch ($Target) {
    "pages" {
        $LocalPaths += "user/pages/"
        $RemoteTargets += "$CleanRemote/user/pages/"
    }
    "config" {
        $LocalPaths += "user/config/"
        $RemoteTargets += "$CleanRemote/user/config/"
    }
    "both" {
        $LocalPaths += "user/pages/"
        $RemoteTargets += "$CleanRemote/user/pages/"
        $LocalPaths += "user/config/"
        $RemoteTargets += "$CleanRemote/user/config/"
    }
    "user" {
        $LocalPaths += "user/"
        $RemoteTargets += "$CleanRemote/user/"
    }
}

Write-Host "`n🚀 Starting Deployment Process..." -ForegroundColor Green
Write-Host "Method:      $DeployMethod"
Write-Host "Target Host: ${DeployHost}:${DeployPort}"
Write-Host "Target Type: $Target`n"

Set-Location $ProjectRoot

if ($DeployMethod -eq "rsync") {
    $rsyncCmd = Get-Command rsync -ErrorAction SilentlyContinue
    if (-not $rsyncCmd) {
        Write-Host "❌ Error: 'rsync' tool is not available in PATH on Windows." -ForegroundColor Red
        Write-Host "💡 Please install Git for Windows (MSYS2/Bash) or set DEPLOY_METHOD=ftp in .env.deploy." -ForegroundColor Yellow
        exit 1
    }

    $sshOpt = "ssh -p $DeployPort"
    if (-not [string]::IsNullOrWhiteSpace($DeployKeyPath) -and (Test-Path $DeployKeyPath)) {
        $sshOpt = "ssh -i `"$DeployKeyPath`" -p $DeployPort"
    }

    for ($i = 0; $i -lt $LocalPaths.Count; $i++) {
        $src = $LocalPaths[$i]
        $dest = "${DeployUser}@${DeployHost}:" + $RemoteTargets[$i]

        Write-Host "📦 Syncing local [$src] ===> remote [$dest]" -ForegroundColor Yellow
        & rsync -avz --delete -e "$sshOpt" --exclude=".git*" --exclude="cache/*" --exclude="logs/*" --exclude="tmp/*" "$src" "$dest"
    }
}
elseif ($DeployMethod -eq "ftp") {
    Write-Host "📡 Using WebClient/FTP for deployment..." -ForegroundColor Yellow
    for ($i = 0; $i -lt $LocalPaths.Count; $i++) {
        $srcDir = Get-Item $LocalPaths[$i]
        $files = Get-ChildItem -Path $srcDir.FullName -Recurse -File | Where-Object { $_.FullName -notmatch "\\cache\\" -and $_.FullName -notmatch "\\logs\\" }
        
        foreach ($file in $files) {
            $relativePath = $file.FullName.Substring($ProjectRoot.Path.Length + 1).Replace("\", "/")
            $ftpUrl = "ftp://${DeployHost}:${DeployPort}/${CleanRemote}/${relativePath}"
            
            Write-Host "Uploading $relativePath ..."
            $webclient = New-Object System.Net.WebClient
            $webclient.Credentials = New-Object System.Net.NetworkCredential($DeployUser, $DeployPassword)
            try {
                $webclient.UploadFile($ftpUrl, "STOR", $file.FullName)
            } catch {
                Write-Host "⚠️ FTP Upload Warning ($relativePath): $_" -ForegroundColor Yellow
            }
        }
    }
}

Write-Host "`n✅ Deployment completed successfully!" -ForegroundColor Green

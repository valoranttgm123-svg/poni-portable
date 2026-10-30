<#
.SYNOPSIS
    Memperbarui Poni_1.3.0_portable di repository GitHub.

.DESCRIPTION
    Skrip ini menyalin berkas portable .exe terbaru dari folder Downloads,
    memperbarui README.md dengan versi baru, lalu melakukan commit & push
    ke GitHub.

.PARAMETER SourcePath
    Path ke berkas .exe sumber (default: ~/Downloads/Poni_1.3.0_portable.exe).

.PARAMETER Version
    Versi baru Poni (default: diekstrak dari nama berkas, misal 1.3.0).

.PARAMETER Message
    Pesan commit (default: "Update Poni to v{Version}").

.EXAMPLE
    # Update dengan berkas default
    .\update-poni.ps1

.EXAMPLE
    # Update dengan berkas khusus dan versi eksplisit
    .\update-poni.ps1 -SourcePath "C:\Downloads\Poni_2.0.0_portable.exe" -Version "2.0.0"
#>

param(
    [string]$SourcePath = "$env:USERPROFILE\Downloads\Poni_1.3.0_portable.exe",
    [string]$Version,
    [string]$Message
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# === Resolve repo root (folder where this script lives) ===
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

# === Validate source file ===
if (-not (Test-Path $SourcePath)) {
    Write-Error "Berkas sumber tidak ditemukan: $SourcePath"
    exit 1
}

# === Extract version from filename if not provided ===
if (-not $Version) {
    if ($SourcePath -match 'Poni_?([0-9]+\.[0-9]+\.[0-9]+)_') {
        $Version = $Matches[1]
    } else {
        $Version = "unknown"
    }
}

# === Extract filename ===
$FileName = [System.IO.Path]::GetFileName($SourcePath)

# === Build commit message ===
if (-not $Message) {
    $Message = "Update Poni to v$Version"
}

Write-Host "=== Poni Repository Updater ===" -ForegroundColor Cyan
Write-Host "Sumber      : $SourcePath"
Write-Host "Nama berkas  : $FileName"
Write-Host "Versi       : $Version"
Write-Host "Commit msg  : $Message"
Write-Host ""

# === Copy the EXE into the repo ===
$DestPath = Join-Path $RepoRoot $FileName
Write-Host "Menyalin berkas..." -ForegroundColor Yellow
Copy-Item -Path $SourcePath -Destination $DestPath -Force

# === Update README.md ===
$NewReadme = @"
# Poni $Version Portable

This repository contains the **Poni $Version Portable** Windows application.

## Files

- `$FileName` — standalone portable executable

## Usage

1. Download `$FileName` from the [Releases](https://github.com/valoranttgm123-svg/poni-portable/releases) or from the repository root.
2. Double-click the `.exe` to run Poni — no installation required.

## Notes

- This is the portable edition; it does not require an installer.
- The application is a Windows PE executable.
"@
Set-Content -Path (Join-Path $RepoRoot "README.md") -Value $NewReadme

# === Git operations ===
Write-Host "Staging berkas..." -ForegroundColor Yellow
git add -A

Write-Host "Membuat commit..." -ForegroundColor Yellow
git commit -m $Message

Write-Host "Pushing ke GitHub..." -ForegroundColor Yellow
git push

Write-Host "✅ Pembaruan selesai!" -ForegroundColor Green
Write-Host "Repository: https://github.com/valoranttgm123-svg/poni-portable"

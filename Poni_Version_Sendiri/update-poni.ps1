<#
.SYNOPSIS
    Memperbarui Poni Versi Sendiri di repository lokal.

.DESCRIPTION
    Skrip ini memperbarui berkas executable dan README.md untuk Poni Versi Sendiri,
    lalu melakukan commit & push ke repository GitHub pengguna.

.PARAMETER SourcePath
    Path ke berkas .exe sumber (default: folder lokal Poni_Version_Sendiri).

.PARAMETER Version
    Versi baru Poni Versi Sendiri (default: diekstrak dari nama berkas).

.PARAMETER Message
    Pesan commit (default: "Update Poni Versi Sendiri ke v{Version}").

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
    $Message = "Update Poni Versi Sendiri ke v$Version"
}

Write-Host "=== Poni Versi Sendiri Updater ===" -ForegroundColor Cyan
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

This repository contains **Poni $Version Portable** — a customized Windows application built upon the Poni Portable framework.

## Files

- `$FileName` — standalone portable executable

## Usage

1. Download `$FileName` from the [Releases](https://github.com/valoranttgm123-svg/poni-portable/releases) or from the repository root.
2. Double-click the `.exe` to run Poni — no installation required.

## Notes

- This is a personalized version built for specific use cases.
- Built upon the original Poni 1.3.0 Portable framework with custom modifications.
- Portable edition: no installer required, completely self-contained.
- Application structure: Windows PE executable.

## Update Information

- Run this script again to check for updates to this custom version.
- For updates to the original Poni framework, visit: https://github.com/valoranttgm123-svg/poni-portable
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
Write-Host "Repository: https://github.com/nama-user/poni-versi-sendiri"
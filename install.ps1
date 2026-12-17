# One-shot Lyn install (Windows PowerShell).
# Prefers GitHub release; else builds via Lyn-vault if LYN_ROOT + LYN_VAULT exist.
$ErrorActionPreference = "Stop"

$DestDir = if ($env:LYN_INSTALL_ROOT) { Join-Path $env:LYN_INSTALL_ROOT "bin" } else { Join-Path $env:LOCALAPPDATA "lyn" }
New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
$Dest = Join-Path $DestDir "lyn.exe"
$Url = "https://github.com/tobbikz/Lyn/releases/latest/download/lyn-windows-x86_64.exe"

$downloaded = $false
try {
  Write-Host "-> downloading latest Windows release..."
  Invoke-WebRequest -Uri $Url -OutFile $Dest -UseBasicParsing
  if ((Get-Item $Dest).Length -lt 64KB) {
    throw "download was too small to be lyn.exe"
  }
  $downloaded = $true
  Write-Host "-> installed: $Dest"
} catch {
  Write-Host "-> download failed ($($_.Exception.Message)); trying source build..."
  if (Test-Path $Dest) { Remove-Item -Force $Dest }
}

if (-not $downloaded) {
  $Root = if ($env:LYN_ROOT) { $env:LYN_ROOT } else { Join-Path $env:USERPROFILE "Projects\lyn" }
  $Vault = if ($env:LYN_VAULT) { $env:LYN_VAULT } else { Join-Path $env:USERPROFILE "Projects\Lyn-vault" }
  $Build = Join-Path $Vault "scripts\build_lyn_fs.sh"
  if (-not (Test-Path $Build)) {
    throw "Release missing and $Build not found. Set LYN_ROOT + LYN_VAULT, or wait for a Windows release asset."
  }
  # Git Bash / WSL helper for asm FE build on Windows when release is absent
  $bash = Get-Command bash -ErrorAction SilentlyContinue
  if (-not $bash) { throw "bash not found for source build. Install Git Bash or use a release binary." }
  $env:LYN_ROOT = $Root
  $env:LYN_VAULT = $Vault
  & bash $Build
  $Built = Join-Path $Root "target\debug\lyn"
  if (-not (Test-Path $Built)) { $Built = Join-Path $Root "target\debug\lyn.exe" }
  Copy-Item -Force $Built $Dest
  Write-Host "-> installed: $Dest (source)"
}

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$DestDir*") {
  [Environment]::SetEnvironmentVariable("Path", "$DestDir;$userPath", "User")
  $env:Path = "$DestDir;$env:Path"
  Write-Host "-> added to user PATH: $DestDir (new shells pick this up)"
}

& $Dest --version
Write-Host "OK install"

# Install Lyn on Windows → %LOCALAPPDATA%\lyn\lyn.exe
# Prefers GitHub release; falls back to cargo build (needs Rust).
$ErrorActionPreference = "Stop"

if (-not $PSScriptRoot) {
  Write-Error @"
PSScriptRoot is empty (common with irm|iex).
Clone the repo and run: .\scripts\install.ps1
Or: irm https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.ps1 -OutFile install-lyn.ps1; .\install-lyn.ps1
"@
  exit 1
}

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$DestDir = Join-Path $env:LOCALAPPDATA "lyn"
New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
$Dest = Join-Path $DestDir "lyn.exe"
$Url = "https://github.com/tobbikz/lyn/releases/latest/download/lyn-windows-x86_64.exe"

$downloaded = $false
try {
  Write-Host "-> downloading latest Windows release..."
  Invoke-WebRequest -Uri $Url -OutFile $Dest -UseBasicParsing
  if ((Get-Item $Dest).Length -lt 500KB) {
    throw "download was too small to be lyn.exe"
  }
  $downloaded = $true
  Write-Host "-> installed: $Dest"
} catch {
  Write-Host "-> download failed ($($_.Exception.Message)); building from source..."
  if (Test-Path $Dest) { Remove-Item -Force $Dest }
}

if (-not $downloaded) {
  if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    throw "cargo not found. Install Rust from https://rustup.rs/ then re-run."
  }
  Set-Location $Root
  Write-Host "-> building release (lync)..."
  cargo build -p lync --bin lyn --release
  if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }
  $Src = Join-Path $Root "target\release\lyn.exe"
  if (-not (Test-Path $Src)) {
    throw "binary not found at $Src"
  }
  Copy-Item -Force $Src $Dest
  Write-Host "-> installed: $Dest"
}

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$DestDir*") {
  Write-Host "-> adding $DestDir to user PATH"
  [Environment]::SetEnvironmentVariable("Path", "$UserPath;$DestDir", "User")
  $env:Path = "$DestDir;$env:Path"
}

Write-Host "-> ok: $Dest"
& $Dest --help 2>$null | Select-Object -First 1
Write-Host "done. Open a new shell if 'lyn' is not found yet."

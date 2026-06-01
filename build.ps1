<#
.SYNOPSIS
    CMake build task runner for Windows PowerShell.
    Usage: .\build.ps1 [task]

.DESCRIPTION
    Tasks:
      configure       Configure the project (Debug, generates build/)
      build     [b]   Configure if needed, then compile Debug    [DEFAULT]
      release   [r]   Configure + compile in Release mode
      run             Build Debug, then run the executable
      run-release     Build Release, then run the executable
      clean     [c]   Delete the build/ directory
      rebuild         Clean then build Debug
      help      [h]   Show this task list
#>

param(
    [string]$Task = "build"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --------------------------------------------------------------------------- #
# Colour helpers
# --------------------------------------------------------------------------- #
function Write-Step ($msg) { Write-Host "`n> $msg" -ForegroundColor Cyan }
function Write-Ok   ($msg) { Write-Host "  [OK]  $msg" -ForegroundColor Green }
function Write-Fail ($msg) { Write-Host "  [ERR] $msg" -ForegroundColor Red }
function Write-Info ($msg) { Write-Host "  $msg" -ForegroundColor DarkGray }

# --------------------------------------------------------------------------- #
# Locate cmake
# --------------------------------------------------------------------------- #
$CmakeCmd = Get-Command cmake -ErrorAction SilentlyContinue
if ($CmakeCmd) {
    $Cmake = $CmakeCmd.Source
} elseif (Test-Path "C:\Program Files\CMake\bin\cmake.exe") {
    $Cmake = "C:\Program Files\CMake\bin\cmake.exe"
} else {
    Write-Fail "cmake not found. Install CMake or add it to PATH."
    exit 1
}

# --------------------------------------------------------------------------- #
# Read project name from CMakeLists.txt
# --------------------------------------------------------------------------- #
# project() is multi-line; name is on the line after 'project('
$Lines       = Get-Content "CMakeLists.txt"
$ProjIdx     = ($Lines | Select-String -Pattern '^\s*project\s*\(').LineNumber  # 1-based
$ProjectName = if ($ProjIdx) {
    ($Lines[$ProjIdx] -replace '#.*', '').Trim().Split()[0]   # next line, strip comments
} else { $null }

if (-not $ProjectName) {
    Write-Fail "Could not parse project name from CMakeLists.txt."
    exit 1
}

# --------------------------------------------------------------------------- #
# Helper functions
# --------------------------------------------------------------------------- #
function Invoke-Configure ([string]$Config = "Debug") {
    Write-Step "Configuring ($Config)..."
    & $Cmake -S . -B build -DCMAKE_BUILD_TYPE=$Config
    if ($LASTEXITCODE -ne 0) { Write-Fail "Configure failed."; exit 1 }
    Write-Ok "Configure done."
}

function Invoke-Build ([string]$Config = "Debug") {
    if (-not (Test-Path "build")) { Invoke-Configure $Config }
    Write-Step "Compiling ($Config)..."
    & $Cmake --build build --config $Config
    if ($LASTEXITCODE -ne 0) { Write-Fail "Build failed."; exit 1 }
    Write-Ok "Build done."
}

function Get-ExePath ([string]$Config) {
    # MSVC multi-config: build/bin/<Config>/
    $p = "build\bin\$Config\$ProjectName.exe"
    if (Test-Path $p) { return $p }
    # Single-config generators (Ninja / Makefiles): build/bin/
    $p = "build\bin\$ProjectName.exe"
    if (Test-Path $p) { return $p }
    return $null
}

# --------------------------------------------------------------------------- #
# Task dispatch
# --------------------------------------------------------------------------- #
switch ($Task.ToLower()) {

    { $_ -in "configure", "cfg" } {
        Invoke-Configure "Debug"
    }

    { $_ -in "build", "b" } {
        Invoke-Build "Debug"
    }

    { $_ -in "release", "r" } {
        if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
        Invoke-Configure "Release"
        Invoke-Build "Release"
    }

    "run" {
        Invoke-Build "Debug"
        $Exe = Get-ExePath "Debug"
        if (-not $Exe) { Write-Fail "Executable not found after build."; exit 1 }
        Write-Step "Running $ProjectName (Debug)..."
        Write-Info $Exe
        Write-Host ""
        & ".\$Exe"
    }

    { $_ -in "run-release", "rr" } {
        if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
        Invoke-Configure "Release"
        Invoke-Build "Release"
        $Exe = Get-ExePath "Release"
        if (-not $Exe) { Write-Fail "Executable not found after build."; exit 1 }
        Write-Step "Running $ProjectName (Release)..."
        Write-Info $Exe
        Write-Host ""
        & ".\$Exe"
    }

    { $_ -in "clean", "c" } {
        Write-Step "Cleaning build directory..."
        if (Test-Path "build") {
            Remove-Item -Recurse -Force "build"
            Write-Ok "build/ removed."
        } else {
            Write-Info "Nothing to clean."
        }
    }

    "rebuild" {
        Write-Step "Cleaning..."
        if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
        Invoke-Build "Debug"
    }

    { $_ -in "help", "h", "--help", "-h" } {
        Write-Host ""
        Write-Host "  build.ps1 -- Task Runner for $ProjectName" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "  Usage:  .\build.ps1 [task]" -ForegroundColor White
        Write-Host ""
        Write-Host "  Tasks:" -ForegroundColor Yellow
        Write-Host "    configure       Configure project (Debug)"
        Write-Host "    build     [b]   Configure if needed + compile Debug  (default)"
        Write-Host "    release   [r]   Clean configure + compile Release"
        Write-Host "    run             Build Debug + run"
        Write-Host "    run-release     Build Release + run"
        Write-Host "    clean     [c]   Delete build/"
        Write-Host "    rebuild         Clean + build Debug"
        Write-Host "    help      [h]   Show this list"
        Write-Host ""
    }

    default {
        Write-Fail "Unknown task: '$Task'. Run  .\build.ps1 help  for available tasks."
        exit 1
    }
}

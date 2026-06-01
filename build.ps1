<#
.SYNOPSIS
    CMake build task runner for Windows PowerShell.
    Usage: .\build.ps1 [task]

.DESCRIPTION
    Tasks:
      configure       Configure Debug build (generates build/debug/)
      build     [b]   Configure if needed, then compile Debug    [DEFAULT]
      release   [r]   Configure if needed, then compile Release
      run             Build Debug, then run the executable
      run-release     Build Release, then run the executable
      test      [t]   Build Debug, then run CTest
      clean     [c]   Delete all build directories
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
function Write-Warn ($msg) { Write-Host "  [!]   $msg" -ForegroundColor Yellow }
function Write-Fail ($msg) { Write-Host "  [ERR] $msg" -ForegroundColor Red }
function Write-Info ($msg) { Write-Host "  $msg" -ForegroundColor DarkGray }

# --------------------------------------------------------------------------- #
# Locate cmake / ctest
# --------------------------------------------------------------------------- #
function Find-Tool ([string]$Name, [string]$FallbackPath) {
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if ($FallbackPath -and (Test-Path $FallbackPath)) { return $FallbackPath }
    Write-Fail "$Name not found. Install CMake or add it to PATH."
    exit 1
}

$CmakeDir = "C:\Program Files\CMake\bin"
$Cmake    = Find-Tool "cmake" "$CmakeDir\cmake.exe"
$Ctest    = Find-Tool "ctest" "$CmakeDir\ctest.exe"

# --------------------------------------------------------------------------- #
# Read project name from CMakeLists.txt
# --------------------------------------------------------------------------- #
# project() is multi-line; the name is on the line after 'project('
$Lines       = Get-Content "CMakeLists.txt"
$ProjIdx     = ($Lines | Select-String -Pattern '^\s*project\s*\(').LineNumber  # 1-based
$ProjectName = if ($ProjIdx) {
    ($Lines[$ProjIdx] -replace '#.*', '').Trim().Split()[0]
} else { $null }

if (-not $ProjectName) {
    Write-Fail "Could not parse project name from CMakeLists.txt."
    exit 1
}

# Warn if the user forgot to rename from the template default
if ($ProjectName -eq "MyApp") {
    Write-Warn "Project name is still 'MyApp'. Update project() in CMakeLists.txt."
}

# --------------------------------------------------------------------------- #
# Build directory layout
#   build/debug/    -- Debug configuration
#   build/release/  -- Release configuration
# --------------------------------------------------------------------------- #
$BuildDebug   = "build\debug"
$BuildRelease = "build\release"

# --------------------------------------------------------------------------- #
# Helper functions
# --------------------------------------------------------------------------- #
function Invoke-Configure ([string]$Config = "Debug") {
    $Dir = if ($Config -eq "Release") { $BuildRelease } else { $BuildDebug }
    if (Test-Path $Dir) {
        Write-Info "Already configured -- skipping configure for $Config."
        return
    }
    Write-Step "Configuring ($Config) -> $Dir ..."
    & $Cmake -S . -B $Dir -DCMAKE_BUILD_TYPE=$Config
    if ($LASTEXITCODE -ne 0) { Write-Fail "Configure failed."; exit 1 }
    Write-Ok "Configure done."
}

function Invoke-Build ([string]$Config = "Debug") {
    Invoke-Configure $Config
    $Dir = if ($Config -eq "Release") { $BuildRelease } else { $BuildDebug }
    Write-Step "Compiling ($Config)..."
    & $Cmake --build $Dir --config $Config
    if ($LASTEXITCODE -ne 0) { Write-Fail "Build failed."; exit 1 }
    Write-Ok "Build done."
}

function Get-ExePath ([string]$Config) {
    $Dir = if ($Config -eq "Release") { $BuildRelease } else { $BuildDebug }
    # MSVC multi-config: <build-dir>/bin/<Config>/
    $p = "$Dir\bin\$Config\$ProjectName.exe"
    if (Test-Path $p) { return $p }
    # Single-config generators (Ninja/Makefiles): <build-dir>/bin/
    $p = "$Dir\bin\$ProjectName.exe"
    if (Test-Path $p) { return $p }
    return $null
}

function Invoke-Clean ([string]$Which = "all") {
    Write-Step "Cleaning build directories..."
    $Removed = $false
    if ($Which -in "all","debug"   -and (Test-Path $BuildDebug))   { Remove-Item -Recurse -Force $BuildDebug;   Write-Ok "build/debug/ removed.";   $Removed = $true }
    if ($Which -in "all","release" -and (Test-Path $BuildRelease)) { Remove-Item -Recurse -Force $BuildRelease; Write-Ok "build/release/ removed."; $Removed = $true }
    if (-not $Removed) { Write-Info "Nothing to clean." }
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
        Invoke-Build "Release"
        $Exe = Get-ExePath "Release"
        if (-not $Exe) { Write-Fail "Executable not found after build."; exit 1 }
        Write-Step "Running $ProjectName (Release)..."
        Write-Info $Exe
        Write-Host ""
        & ".\$Exe"
    }

    { $_ -in "test", "t" } {
        Invoke-Build "Debug"
        Write-Step "Running tests (Debug)..."
        & $Ctest --test-dir $BuildDebug --output-on-failure -C Debug
        if ($LASTEXITCODE -ne 0) { Write-Fail "Tests failed."; exit 1 }
        Write-Ok "All tests passed."
    }

    { $_ -in "clean", "c" } {
        Invoke-Clean "all"
    }

    "clean-debug" {
        Invoke-Clean "debug"
    }

    "clean-release" {
        Invoke-Clean "release"
    }

    "rebuild" {
        Invoke-Clean "debug"
        Invoke-Build "Debug"
    }

    { $_ -in "help", "h", "--help", "-h" } {
        Write-Host ""
        Write-Host "  build.ps1 -- Task Runner for $ProjectName" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "  Usage:  .\build.ps1 [task]" -ForegroundColor White
        Write-Host ""
        Write-Host "  Tasks:" -ForegroundColor Yellow
        Write-Host "    configure         Configure Debug (build/debug/)"
        Write-Host "    build       [b]   Configure if needed + compile Debug  (default)"
        Write-Host "    release     [r]   Configure if needed + compile Release"
        Write-Host "    run               Build Debug + run"
        Write-Host "    run-release       Build Release + run"
        Write-Host "    test        [t]   Build Debug + run CTest"
        Write-Host "    clean       [c]   Delete all build directories"
        Write-Host "    clean-debug       Delete build/debug/ only"
        Write-Host "    clean-release     Delete build/release/ only"
        Write-Host "    rebuild           Clean debug + build Debug"
        Write-Host "    help        [h]   Show this list"
        Write-Host ""
        Write-Host "  Build directories:" -ForegroundColor Yellow
        Write-Host "    build/debug/      Debug artifacts"
        Write-Host "    build/release/    Release artifacts"
        Write-Host ""
    }

    default {
        Write-Fail "Unknown task: '$Task'. Run  .\build.ps1 help  for available tasks."
        exit 1
    }
}

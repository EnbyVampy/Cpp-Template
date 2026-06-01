#!/usr/bin/env bash
# =============================================================================
# build.sh -- CMake task runner (Git Bash / WSL / macOS / Linux)
#
# Usage: bash build.sh [task]
#
# Tasks:
#   configure         Configure Debug build (generates build/debug/)
#   build      [b]    Configure if needed, then compile Debug    [DEFAULT]
#   release    [r]    Configure if needed, then compile Release
#   run               Build Debug, then run the executable
#   run-release       Build Release, then run the executable
#   test       [t]    Build Debug, then run CTest
#   clean      [c]    Delete all build directories
#   rebuild           Clean debug then build Debug
#   help       [h]    Show this task list
# =============================================================================
set -euo pipefail

TASK="${1:-build}"

# --------------------------------------------------------------------------- #
# Colour helpers
# --------------------------------------------------------------------------- #
if [[ -t 1 ]]; then
    CYN='\033[0;36m'; GRN='\033[0;32m'; RED='\033[0;31m'
    YLW='\033[0;33m'; DIM='\033[2m'; RST='\033[0m'; BLD='\033[1m'
else
    CYN=''; GRN=''; RED=''; YLW=''; DIM=''; RST=''; BLD=''
fi

step() { echo -e "\n${CYN}>${RST} $*"; }
ok()   { echo -e "  ${GRN}[OK]${RST}  $*"; }
warn() { echo -e "  ${YLW}[!]${RST}   $*"; }
fail() { echo -e "  ${RED}[ERR]${RST} $*" >&2; exit 1; }
info() { echo -e "  ${DIM}$*${RST}"; }

# --------------------------------------------------------------------------- #
# Locate cmake / ctest
# --------------------------------------------------------------------------- #
find_tool() {
    local name="$1" fallback="${2:-}"
    if command -v "$name" &>/dev/null; then
        echo "$name"; return
    elif [[ -n "$fallback" && -x "$fallback" ]]; then
        echo "$fallback"; return
    fi
    fail "$name not found. Install CMake or add it to PATH."
}

WIN_CMAKE="/c/Program Files/CMake/bin/cmake.exe"
CMAKE=$(find_tool cmake "$WIN_CMAKE")
CTEST=$(find_tool ctest "${WIN_CMAKE/cmake/ctest}")

# --------------------------------------------------------------------------- #
# Read project name from CMakeLists.txt
# --------------------------------------------------------------------------- #
# project() is multi-line; name is on the line after 'project('
PROJECT_NAME=$(awk '/^\s*project\s*\(/{getline; gsub(/#.*/,""); gsub(/[[:space:]]/,""); print; exit}' CMakeLists.txt)
[[ -n "$PROJECT_NAME" ]] || fail "Could not parse project name from CMakeLists.txt."

# Warn if the user forgot to rename from the template default
if [[ "$PROJECT_NAME" == "MyApp" ]]; then
    warn "Project name is still 'MyApp'. Update project() in CMakeLists.txt."
fi

# --------------------------------------------------------------------------- #
# Build directory layout
#   build/debug/    -- Debug configuration
#   build/release/  -- Release configuration
# --------------------------------------------------------------------------- #
BUILD_DEBUG="build/debug"
BUILD_RELEASE="build/release"

# --------------------------------------------------------------------------- #
# Helper functions
# --------------------------------------------------------------------------- #
get_build_dir() {
    [[ "${1:-Debug}" == "Release" ]] && echo "$BUILD_RELEASE" || echo "$BUILD_DEBUG"
}

task_configure() {
    local config="${1:-Debug}"
    local dir; dir=$(get_build_dir "$config")
    if [[ -d "$dir" ]]; then
        info "Already configured -- skipping configure for $config."
        return
    fi
    step "Configuring ($config) -> $dir ..."
    "$CMAKE" -S . -B "$dir" -DCMAKE_BUILD_TYPE="$config"
    ok "Configure done."
}

task_build() {
    local config="${1:-Debug}"
    local dir; dir=$(get_build_dir "$config")
    task_configure "$config"
    step "Compiling ($config)..."
    "$CMAKE" --build "$dir" --config "$config"
    ok "Build done."
}

get_exe() {
    local config="${1:-Debug}"
    local dir; dir=$(get_build_dir "$config")
    # MSVC multi-config layout
    local p1="$dir/bin/${config}/${PROJECT_NAME}.exe"
    [[ -f "$p1" ]] && { echo "$p1"; return; }
    # Linux/macOS single-config layout
    local p2="$dir/bin/${PROJECT_NAME}"
    [[ -f "$p2" ]] && { echo "$p2"; return; }
    echo ""
}

task_clean() {
    local which="${1:-all}"
    step "Cleaning build directories..."
    local removed=false
    if [[ "$which" == "all" || "$which" == "debug" ]] && [[ -d "$BUILD_DEBUG" ]]; then
        rm -rf "$BUILD_DEBUG"; ok "build/debug/ removed."; removed=true
    fi
    if [[ "$which" == "all" || "$which" == "release" ]] && [[ -d "$BUILD_RELEASE" ]]; then
        rm -rf "$BUILD_RELEASE"; ok "build/release/ removed."; removed=true
    fi
    $removed || info "Nothing to clean."
}

task_help() {
    echo ""
    echo -e "  ${BLD}${CYN}build.sh -- Task Runner for ${PROJECT_NAME}${RST}"
    echo ""
    echo -e "  ${BLD}Usage:${RST}  bash build.sh [task]"
    echo ""
    echo -e "  ${YLW}Tasks:${RST}"
    echo "    configure         Configure Debug (build/debug/)"
    echo "    build      [b]    Configure if needed + compile Debug  (default)"
    echo "    release    [r]    Configure if needed + compile Release"
    echo "    run               Build Debug + run"
    echo "    run-release       Build Release + run"
    echo "    test       [t]    Build Debug + run CTest"
    echo "    clean      [c]    Delete all build directories"
    echo "    clean-debug       Delete build/debug/ only"
    echo "    clean-release     Delete build/release/ only"
    echo "    rebuild           Clean debug + build Debug"
    echo "    help       [h]    Show this list"
    echo ""
    echo -e "  ${YLW}Build directories:${RST}"
    echo "    build/debug/      Debug artifacts"
    echo "    build/release/    Release artifacts"
    echo ""
}

# --------------------------------------------------------------------------- #
# Task dispatch
# --------------------------------------------------------------------------- #
case "$TASK" in
    configure|cfg)
        task_configure "Debug"
        ;;
    build|b)
        task_build "Debug"
        ;;
    release|r)
        task_build "Release"
        ;;
    run)
        task_build "Debug"
        exe=$(get_exe "Debug")
        [[ -n "$exe" ]] || fail "Executable not found after build."
        step "Running ${PROJECT_NAME} (Debug)..."
        info "$exe"
        echo ""
        "./$exe"
        ;;
    run-release|rr)
        task_build "Release"
        exe=$(get_exe "Release")
        [[ -n "$exe" ]] || fail "Executable not found after build."
        step "Running ${PROJECT_NAME} (Release)..."
        info "$exe"
        echo ""
        "./$exe"
        ;;
    test|t)
        task_build "Debug"
        step "Running tests (Debug)..."
        "$CTEST" --test-dir "$BUILD_DEBUG" --output-on-failure -C Debug
        ok "All tests passed."
        ;;
    clean|c)
        task_clean "all"
        ;;
    clean-debug)
        task_clean "debug"
        ;;
    clean-release)
        task_clean "release"
        ;;
    rebuild)
        task_clean "debug"
        task_build "Debug"
        ;;
    help|h|--help|-h)
        task_help
        ;;
    *)
        fail "Unknown task: '$TASK'. Run  bash build.sh help  for available tasks."
        ;;
esac

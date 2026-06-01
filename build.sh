#!/usr/bin/env bash
# =============================================================================
# build.sh — CMake task runner (Git Bash / WSL / macOS / Linux)
#
# Usage: bash build.sh [task]
#
# Tasks
# ─────
#   configure         Configure the project (Debug, generates build/)
#   build      [b]    Configure if needed, then compile Debug    [DEFAULT]
#   release    [r]    Configure + compile in Release mode
#   run               Build Debug, then run the executable
#   run-release       Build Release, then run the executable
#   clean      [c]    Delete the build/ directory
#   rebuild           Clean then build Debug
#   help       [h]    Show this task list
# =============================================================================
set -euo pipefail

TASK="${1:-build}"

# ─── Colour helpers ───────────────────────────────────────────────────────────
if [[ -t 1 ]]; then
    CYN='\033[0;36m'; GRN='\033[0;32m'; RED='\033[0;31m'
    YLW='\033[0;33m'; DIM='\033[2m'; RST='\033[0m'; BLD='\033[1m'
else
    CYN=''; GRN=''; RED=''; YLW=''; DIM=''; RST=''; BLD=''
fi

step() { echo -e "\n${CYN}>${RST} $*"; }
ok()   { echo -e "  ${GRN}[OK]${RST}  $*"; }
fail() { echo -e "  ${RED}[ERR]${RST} $*" >&2; exit 1; }
info() { echo -e "  ${DIM}$*${RST}"; }

# ─── Locate cmake ─────────────────────────────────────────────────────────────
if command -v cmake &>/dev/null; then
    CMAKE=cmake
elif [[ -x "/c/Program Files/CMake/bin/cmake.exe" ]]; then
    CMAKE="/c/Program Files/CMake/bin/cmake.exe"
else
    fail "cmake not found. Install CMake or add it to PATH."
fi

# ─── Read project name from CMakeLists.txt ────────────────────────────────────
# project() is multi-line; name is on the line after 'project('
PROJECT_NAME=$(awk '/^\s*project\s*\(/{getline; gsub(/#.*/,""); gsub(/[[:space:]]/,""); print; exit}' CMakeLists.txt)
[[ -n "$PROJECT_NAME" ]] || fail "Could not parse project name from CMakeLists.txt."

# ─── Helper: find the compiled executable ─────────────────────────────────────
get_exe() {
    local config="$1"
    # MSVC multi-config layout
    local p1="build/bin/${config}/${PROJECT_NAME}.exe"
    [[ -f "$p1" ]] && { echo "$p1"; return; }
    # Also try without .exe (Linux/macOS single-config)
    local p2="build/bin/${PROJECT_NAME}"
    [[ -f "$p2" ]] && { echo "$p2"; return; }
    echo ""
}

# ─── Core tasks ───────────────────────────────────────────────────────────────
task_configure() {
    local config="${1:-Debug}"
    step "Configuring ($config)..."
    "$CMAKE" -S . -B build -DCMAKE_BUILD_TYPE="$config"
    ok "Configure done."
}

task_build() {
    local config="${1:-Debug}"
    [[ -d "build" ]] || task_configure "$config"
    step "Compiling ($config)..."
    "$CMAKE" --build build --config "$config"
    ok "Build done → $(get_exe "$config")"
}

task_run() {
    local config="${1:-Debug}"
    task_build "$config"
    local exe
    exe=$(get_exe "$config")
    [[ -n "$exe" ]] || fail "Executable not found after build."
    step "Running ${PROJECT_NAME} (${config})..."
    info "$exe"
    echo ""
    "./$exe"
}

task_clean() {
    step "Cleaning build directory..."
    if [[ -d "build" ]]; then
        rm -rf build
        ok "build/ removed."
    else
        info "Nothing to clean."
    fi
}

task_help() {
    echo ""
    echo -e "  ${BLD}${CYN}build.sh — Task Runner for ${PROJECT_NAME}${RST}"
    echo ""
    echo -e "  ${BLD}Usage:${RST}  bash build.sh [task]"
    echo ""
    echo -e "  ${YLW}Tasks:${RST}"
    echo "    configure         Configure project (Debug)"
    echo "    build      [b]    Configure if needed + compile Debug  (default)"
    echo "    release    [r]    Clean configure + compile Release"
    echo "    run               Build Debug + run"
    echo "    run-release       Build Release + run"
    echo "    clean      [c]    Delete build/"
    echo "    rebuild           Clean + build Debug"
    echo "    help       [h]    Show this list"
    echo ""
}

# ─── Dispatch ─────────────────────────────────────────────────────────────────
case "$TASK" in
    configure|cfg)
        task_configure "Debug"
        ;;
    build|b)
        task_build "Debug"
        ;;
    release|r)
        rm -rf build
        task_configure "Release"
        task_build "Release"
        ;;
    run)
        task_run "Debug"
        ;;
    run-release|rr)
        rm -rf build
        task_configure "Release"
        task_build "Release"
        task_run "Release"
        ;;
    clean|c)
        task_clean
        ;;
    rebuild)
        task_clean
        task_build "Debug"
        ;;
    help|h|--help|-h)
        task_help
        ;;
    *)
        fail "Unknown task: '$TASK'. Run  bash build.sh help  for available tasks."
        ;;
esac

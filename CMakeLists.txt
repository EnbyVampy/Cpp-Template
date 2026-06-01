cmake_minimum_required(VERSION 3.20)

# ─────────────────────────────────────────────────────────────────────────────
# Project Definition
# ─────────────────────────────────────────────────────────────────────────────
project(
    MyApp          # TODO: Rename your project here
    VERSION 0.1.0
    DESCRIPTION "A short description of the application."
    LANGUAGES CXX
)

# Register the cmake/ directory so custom modules can be included by name
list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake")

# -----------------------------------------------------------------------------
# Global C++ Standard
# -----------------------------------------------------------------------------
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# ─────────────────────────────────────────────────────────────────────────────
# Output Directories
# ─────────────────────────────────────────────────────────────────────────────
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")

# CMAKE_BUILD_TYPE only applies to single-config generators (Ninja, Makefiles).
# Multi-config generators (Visual Studio, Xcode) select the config at build time
# via --config, so this block is intentionally skipped for them.
get_property(_multiConfig GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(_multiConfig)
    message(STATUS "Build type: (multi-config -- set via --config at build time)")
    # Suppress the CMake warning about CMAKE_BUILD_TYPE being unused on multi-config generators
    set(_ignore "${CMAKE_BUILD_TYPE}")
elseif(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Build type (Debug, Release, RelWithDebInfo, MinSizeRel)" FORCE)
    message(STATUS "Build type: ${CMAKE_BUILD_TYPE} (defaulted)")
else()
    message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
endif()

# -----------------------------------------------------------------------------
# Subdirectories
# -----------------------------------------------------------------------------
enable_testing()          # Must be in the root CMakeLists for CTest discovery
add_subdirectory(src)
add_subdirectory(tests)

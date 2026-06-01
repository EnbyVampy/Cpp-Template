# Source files are collected automatically.
# Add any new .cpp files to the src/ directory and they will be picked up.
file(GLOB_RECURSE SOURCES CONFIGURE_DEPENDS "*.cpp")

add_executable(${PROJECT_NAME} ${SOURCES})

target_include_directories(${PROJECT_NAME}
    PRIVATE
        "${PROJECT_SOURCE_DIR}/include"
)

# -----------------------------------------------------------------------------
# Compiler Warnings — defined in cmake/CompilerWarnings.cmake
# -----------------------------------------------------------------------------
include(CompilerWarnings)
target_apply_warnings(${PROJECT_NAME})

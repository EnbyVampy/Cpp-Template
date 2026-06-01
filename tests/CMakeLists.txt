# =============================================================================
# tests/CMakeLists.txt
#
# Add test executables here. Each test is a small standalone program that
# returns 0 on success and non-zero on failure — CTest checks the exit code.
#
# Pattern for adding a test:
#
#   add_executable(test_<name> test_<name>.cpp)
#   target_include_directories(test_<name> PRIVATE "${PROJECT_SOURCE_DIR}/include")
#   add_test(NAME <Name> COMMAND test_<name>)
#
# Run all tests:
#   cmake --build build/debug && ctest --test-dir build/debug --output-on-failure
#   or:  .\build.ps1 test  /  bash build.sh test
# =============================================================================

# ----------------------------------------------------------------------------- #
# Example test — remove or rename for real tests
# ----------------------------------------------------------------------------- #
add_executable(test_example test_example.cpp)

target_include_directories(test_example
    PRIVATE
        "${PROJECT_SOURCE_DIR}/include"
)

target_compile_options(test_example PRIVATE
    $<IF:$<CXX_COMPILER_ID:MSVC>,/W4,-Wall -Wextra -Wpedantic>
)

add_test(NAME ExampleTest COMMAND test_example)

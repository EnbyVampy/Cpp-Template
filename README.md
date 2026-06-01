# C++ Application Template

A minimal, ready-to-clone C++ application template built with CMake.

---

## Quick Start

> Follow these steps every time you create a new project from this template.

**Step 1 — Clone the template**
```bash
git clone "<path-to-template>" MyProjectName
cd MyProjectName
```

**Step 2 — Rename the project**

Open `CMakeLists.txt` and update the `project()` name on line 7:
```cmake
project(
    MyProjectName    # <-- change this
    ...
)
```

**Step 3 — Build**
```powershell
.\build.ps1          # Windows PowerShell
bash build.sh        # Git Bash / WSL / Linux / macOS
```

**Step 4 — Run**
```powershell
.\build.ps1 run      # Windows PowerShell
bash build.sh run    # Git Bash / WSL / Linux / macOS
```

**Step 5 — Run tests**
```powershell
.\build.ps1 test     # Windows PowerShell
bash build.sh test   # Git Bash / WSL / Linux / macOS
```

That's it. Add your source files to `src/`, headers to `include/`, and tests to `tests/`.

---

## Project Structure

```
C++ Application/
├── .clang-format        # Code style configuration
├── CHANGELOG.md         # Version history
├── CMakeLists.txt       # Root CMake configuration
├── CMakePresets.json    # Named build presets (debug, release, asan-debug)
├── build.ps1            # PowerShell task runner (Windows)
├── build.sh             # Bash task runner (Git Bash / WSL / Linux / macOS)
├── cmake/
│   ├── CompilerWarnings.cmake   # target_apply_warnings() helper
│   └── Sanitizers.cmake         # target_enable_sanitizers() helper
├── src/
│   ├── CMakeLists.txt   # Executable target definition
│   └── main.cpp         # Application entry point
├── include/             # Public/shared headers
└── tests/
    ├── CMakeLists.txt   # CTest target definitions
    └── test_example.cpp # Example test (delete or replace)
```

---

## Getting Started

### 1. Clone the template

```bash
git clone "<path-to-template>" MyProjectName
cd MyProjectName
```

### 2. Rename the project

Open `CMakeLists.txt` and update the `project()` line:

```cmake
project(MyProjectName VERSION 0.1.0 ...)
```

### 3. Build & Run using the task runner

**Windows (PowerShell):**

```powershell
.\build.ps1           # build Debug (default)
.\build.ps1 run       # build + run Debug
.\build.ps1 release   # build Release
.\build.ps1 help      # show all tasks
```

**Git Bash / WSL / Linux / macOS:**

```bash
bash build.sh         # build Debug (default)
bash build.sh run     # build + run Debug
bash build.sh release # build Release
bash build.sh help    # show all tasks
```

### Available Tasks

| Task | Shorthand | Description |
|---|---|---|
| `configure` | `cfg` | Configure Debug (`build/debug/`) |
| `build` | `b` | Configure if needed, compile Debug *(default)* |
| `release` | `r` | Configure if needed, compile Release |
| `run` | | Build Debug, then run |
| `run-release` | `rr` | Build Release, then run |
| `test` | `t` | Build Debug, then run CTest |
| `clean` | `c` | Delete all build directories |
| `clean-debug` | | Delete `build/debug/` only |
| `clean-release` | | Delete `build/release/` only |
| `rebuild` | | Clean debug + build Debug |
| `help` | `h` | Show task list |

---

### Raw CMake Commands

Use these if you prefer to drive CMake directly without the build scripts.

**Configure**
```bash
# Debug (single-config generators: Ninja, Makefiles)
cmake -S . -B build/debug -DCMAKE_BUILD_TYPE=Debug

# Release
cmake -S . -B build/release -DCMAKE_BUILD_TYPE=Release
```

**Build**
```bash
cmake --build build/debug                      # Debug
cmake --build build/release --config Release   # Release (MSVC)
cmake --build build/release                    # Release (Ninja/Makefiles)
```

**Using presets (CMakePresets.json)**
```bash
cmake --preset debug                # configure Debug  -> build/debug/
cmake --preset release              # configure Release -> build/release/
cmake --preset asan-debug           # configure Debug + sanitizers

cmake --build --preset debug        # build Debug
cmake --build --preset release      # build Release
```

**Run tests**
```bash
ctest --test-dir build/debug --output-on-failure -C Debug
ctest --test-dir build/release --output-on-failure -C Release

# Or using test presets:
ctest --preset debug
ctest --preset release
```

**Clean**
```bash
# Remove a build directory entirely
rm -rf build/debug      # Linux / macOS / Git Bash
Remove-Item -Recurse -Force build\debug   # PowerShell
```

---

## Customisation Checklist

- [ ] Rename the project in `CMakeLists.txt` (`project(MyApp ...)`)
- [ ] Update the version and description
- [ ] Add your source files to `src/`
- [ ] Add shared headers to `include/`
- [ ] Replace `tests/test_example.cpp` with real tests
- [ ] Add third-party dependencies (via `find_package` or `FetchContent`)

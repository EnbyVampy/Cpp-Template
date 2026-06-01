# C++ Application Template

A minimal, ready-to-clone C++ application template built with CMake.

## Project Structure

```
C++ Application/
├── CMakeLists.txt       # Root CMake configuration
├── build.ps1            # PowerShell task runner (Windows)
├── build.sh             # Bash task runner (Git Bash / WSL / Linux / macOS)
├── src/
│   ├── CMakeLists.txt   # Executable target definition
│   └── main.cpp         # Application entry point
├── include/             # Public/shared headers
└── README.md
```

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
| `configure` | `cfg` | Run CMake configure (Debug) |
| `build` | `b` | Configure if needed, compile Debug *(default)* |
| `release` | `r` | Clean configure + compile Release |
| `run` | | Build Debug, then run |
| `run-release` | `rr` | Build Release, then run |
| `clean` | `c` | Delete `build/` |
| `rebuild` | | Clean + build Debug |
| `help` | `h` | Show task list |

### Raw CMake (without the task runner)

```bash
cmake -S . -B build                              # configure Debug
cmake --build build                              # compile
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release   # configure Release
cmake --build build --config Release             # compile Release
```

## Customisation Checklist

- [ ] Rename the project in `CMakeLists.txt` (`project(MyApp ...)`)
- [ ] Update the version and description
- [ ] Add your source files to `src/`
- [ ] Add shared headers to `include/`
- [ ] Add third-party dependencies (via `find_package` or `FetchContent`)

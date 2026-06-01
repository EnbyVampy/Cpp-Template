# C++ Application Template

A minimal, ready-to-clone C++ application template built with CMake.

## Project Structure

```
C++ Application/
├── CMakeLists.txt       # Root CMake configuration
├── src/
│   ├── CMakeLists.txt   # Executable target definition
│   └── main.cpp         # Application entry point
├── include/             # Public/shared headers
└── README.md
```

## Getting Started

### 1. Clone / copy this template
Rename the project folder and update the `project()` name in [CMakeLists.txt](CMakeLists.txt).

### 2. Configure & Build

```bash
# Create and enter a build directory
cmake -S . -B build

# Build (Debug by default)
cmake --build build

# Build in Release mode
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

### 3. Run

```bash
./build/bin/MyApp        # Linux / macOS
.\build\bin\MyApp.exe    # Windows
```

## Customisation Checklist

- [ ] Rename the project in [CMakeLists.txt](CMakeLists.txt) (`project(MyApp ...)`)
- [ ] Update the version and description
- [ ] Add your source files to `src/`
- [ ] Add shared headers to `include/`
- [ ] Add third-party dependencies (via `find_package` or `FetchContent`)

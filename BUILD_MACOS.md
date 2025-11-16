# Building iamai-core for macOS

This guide will help you build iamai-core on macOS with Metal acceleration for optimal performance on Apple Silicon (M1/M2/M3) and Intel Macs.

## Prerequisites

1. **Xcode Command Line Tools**
   ```bash
   xcode-select --install
   ```

2. **CMake** (version 3.18 or higher)
   ```bash
   brew install cmake
   ```

3. **Git** (usually pre-installed)
   ```bash
   git --version
   ```

## Quick Build

The easiest way to build is using the provided script:

```bash
./build-macos.sh
```

This script will:
- Initialize all git submodules
- Configure CMake with Metal acceleration enabled
- Build the project with all CPU cores
- Output the library and test executables

## Manual Build

If you prefer to build manually:

```bash
# 1. Initialize submodules
git submodule update --init --recursive

# 2. Create build directory
mkdir -p build-macos
cd build-macos

# 3. Configure with CMake
cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DGGML_METAL=ON \
    -DGGML_METAL_USE_BF16=ON

# 4. Build
cmake --build . --config Release -j$(sysctl -n hw.ncpu)
```

**Note:** For Intel Macs, change `arm64` to `x86_64` in the `-DCMAKE_OSX_ARCHITECTURES` flag.

## Build Output

After building, you'll find:

- **Main library**: `build-macos/core-build/bin/iamai-core.dylib`
- **Test executables**: `build-macos/core-build/bin/test-library` and `test-include`
- **Metal shaders**: `build-macos/llama.cpp-build/bin/ggml-metal.metal`

## Running Tests

```bash
cd build-macos/core-build/bin
./test-library
```

## Metal Acceleration

Metal acceleration is **automatically enabled** on macOS builds. This provides significant performance improvements on Apple Silicon and modern Intel Macs with AMD GPUs.

Features enabled:
- ✅ Metal GPU acceleration
- ✅ BFloat16 support (when available)
- ✅ Optimized for Apple Silicon

## Troubleshooting

### "Cannot find Metal framework"
Make sure you have Xcode Command Line Tools installed:
```bash
xcode-select --install
```

### Build fails with submodule errors
Reinitialize submodules:
```bash
git submodule update --init --recursive --force
```

### Performance issues
Ensure Metal acceleration is working by checking the build output for "Metal framework found".

## Distribution

To distribute your built library to other Mac users:

1. Bundle the `.dylib` file with any Metal shader files (`.metal`)
2. Include any necessary model files
3. Users will need macOS 10.15+ for Metal support

## Universal Binary (Intel + Apple Silicon)

To build a universal binary that runs on both Intel and Apple Silicon:

```bash
cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" \
    -DGGML_METAL=ON
```

Note: This will take longer to build as it compiles for both architectures.

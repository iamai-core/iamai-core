#!/bin/bash

# Build script for macOS (optimized for Apple Silicon M1/M2/M3)
# This script will build iamai-core with Metal acceleration enabled

set -e  # Exit on error

echo "=========================================="
echo "Building iamai-core for macOS"
echo "=========================================="

# Initialize submodules if needed
echo "Updating git submodules..."
git submodule update --init --recursive

# Create build directory
BUILD_DIR="build-macos"
if [ -d "$BUILD_DIR" ]; then
    echo "Cleaning previous build directory..."
    rm -rf "$BUILD_DIR"
fi

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Configure with CMake
echo "Configuring with CMake (Metal acceleration enabled)..."
cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DGGML_METAL=ON \
    -DGGML_METAL_USE_BF16=ON

# Build
echo "Building..."
cmake --build . --config Release -j$(sysctl -n hw.ncpu)

echo "=========================================="
echo "Build complete!"
echo "=========================================="
echo ""
echo "Output files:"
echo "  - Library: $BUILD_DIR/core-build/bin/iamai-core.dylib"
echo "  - Test executables: $BUILD_DIR/core-build/bin/"
echo ""
echo "Metal shaders will be in: $BUILD_DIR/llama.cpp-build/bin/"
echo ""
echo "To run the test:"
echo "  cd $BUILD_DIR/core-build/bin"
echo "  ./test-library"

#!/bin/bash
set -e

# Clipper2 Debian Package Builder
# This script builds Debian packages while keeping packaging separated from source

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGING_DIR="$SCRIPT_DIR"
SOURCE_DIR="${1:-../Clipper2}"
BUILD_DIR="${2:-/tmp/clipper2-build-$$}"

echo "Clipper2 Debian Package Builder"
echo "==============================="
echo "Packaging directory: $PACKAGING_DIR"
echo "Source directory: $SOURCE_DIR"
echo "Build directory: $BUILD_DIR"
echo

# Validate source directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory '$SOURCE_DIR' not found"
    echo "Usage: $0 [source_directory] [build_directory]"
    echo "Example: $0 ../Clipper2"
    exit 1
fi

if [ ! -d "$SOURCE_DIR/CPP" ]; then
    echo "Error: '$SOURCE_DIR' doesn't appear to be a Clipper2 source directory (missing CPP/)"
    exit 1
fi

# Create build directory
echo "Creating build directory..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Copy source to build directory
echo "Copying source files..."
cp -r "$SOURCE_DIR"/* "$BUILD_DIR/"

# Copy debian packaging
echo "Adding Debian packaging..."
cp -r "$PACKAGING_DIR/debian" "$BUILD_DIR/"

# Change to build directory and build
echo "Building packages..."
cd "$BUILD_DIR"
dpkg-buildpackage -us -uc

# Move packages back to packaging directory
echo "Moving packages to packaging directory..."
mv ../*.deb ../*.dsc ../*.changes ../*.buildinfo ../*.ddeb "$PACKAGING_DIR/" 2>/dev/null || true

# Clean up build directory
echo "Cleaning up..."
rm -rf "$BUILD_DIR"

echo
echo "Build complete! Packages available in: $PACKAGING_DIR"
echo "Generated files:"
ls -la "$PACKAGING_DIR"/*.deb "$PACKAGING_DIR"/*.dsc 2>/dev/null || echo "No packages found"
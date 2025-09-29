#!/bin/bash
set -e

# Clipper2 Debian Package Builder
# This script builds Debian packages while keeping packaging separated from source

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGING_DIR="$SCRIPT_DIR"

# Function to show help
show_help() {
    cat << EOF
Clipper2 Debian Package Builder
===============================

USAGE:
    $0 [OPTIONS] [SOURCE_DIR] [BUILD_DIR]

ARGUMENTS:
    SOURCE_DIR    Path to Clipper2 source directory (default: ../Clipper2)
    BUILD_DIR     Temporary build directory (default: /tmp/clipper2-build-\$\$)

OPTIONS:
    -h, --help    Show this help message
    -v, --verbose Enable verbose output
    -k, --keep    Keep build directory after completion
    -q, --quiet   Suppress non-error output

EXAMPLES:
    $0                          # Use default source directory
    $0 ../Clipper2              # Specify source directory
    $0 /path/to/Clipper2 /tmp/build  # Specify both directories
    $0 --verbose ../Clipper2    # Enable verbose output
    $0 --keep                   # Keep build directory for debugging

NOTES:
    - Source directory must contain CPP/ subdirectory
    - Build directory will be created and cleaned up automatically
    - Generated packages will be placed in the packaging directory
    - Use --keep option to preserve build directory for debugging
EOF
}

# Function to cleanup on exit
cleanup() {
    local exit_code=$?
    if [ -n "$BUILD_DIR" ] && [ -d "$BUILD_DIR" ] && [ "$KEEP_BUILD" != "1" ]; then
        echo "Cleaning up build directory..."
        rm -rf "$BUILD_DIR"
    fi
    exit $exit_code
}

# Set trap for cleanup
trap cleanup EXIT INT TERM

# Parse command line options
VERBOSE=0
KEEP_BUILD=0
QUIET=0

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--verbose)
            VERBOSE=1
            shift
            ;;
        -k|--keep)
            KEEP_BUILD=1
            shift
            ;;
        -q|--quiet)
            QUIET=1
            shift
            ;;
        -*)
            echo "Error: Unknown option $1"
            echo "Use --help for usage information"
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

# Set directories from remaining arguments
SOURCE_DIR="${1:-../Clipper2}"
BUILD_DIR="${2:-/tmp/clipper2-build-$$}"

# Logging functions
log() {
    if [ "$QUIET" != "1" ]; then
        echo "$@"
    fi
}

verbose() {
    if [ "$VERBOSE" = "1" ] && [ "$QUIET" != "1" ]; then
        echo "[VERBOSE] $@"
    fi
}

error() {
    echo "Error: $@" >&2
}

# Validate source directory first
if [ ! -d "$SOURCE_DIR" ]; then
    error "Source directory '$SOURCE_DIR' not found"
    error "Usage: $0 [source_directory] [build_directory]"
    error "Example: $0 ../Clipper2"
    error "Use --help for more information"
    exit 1
fi

if [ ! -d "$SOURCE_DIR/CPP" ]; then
    error "'$SOURCE_DIR' doesn't appear to be a Clipper2 source directory (missing CPP/)"
    exit 1
fi

if [ ! -d "$PACKAGING_DIR/debian" ]; then
    error "Debian packaging directory not found: $PACKAGING_DIR/debian"
    exit 1
fi

# Show header after validation
if [ "$QUIET" != "1" ]; then
    log "Clipper2 Debian Package Builder"
    log "==============================="
    log "Packaging directory: $PACKAGING_DIR"
    log "Source directory: $SOURCE_DIR"
    log "Build directory: $BUILD_DIR"
    if [ "$KEEP_BUILD" = "1" ]; then
        log "Build directory will be preserved"
    fi
    log
fi

# Create build directory
log "Creating build directory..."
verbose "Removing existing build directory: $BUILD_DIR"
rm -rf "$BUILD_DIR"
verbose "Creating build directory: $BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Copy source to build directory (excluding build artifacts)
log "Copying source files..."
verbose "Copying from $SOURCE_DIR to $BUILD_DIR (excluding build artifacts)"

# Create rsync command to exclude build artifacts
RSYNC_EXCLUDES=(
    "--exclude=obj-*"
    "--exclude=build"
    "--exclude=CMakeCache.txt"
    "--exclude=CMakeFiles"
    "--exclude=cmake_install.cmake"
    "--exclude=Makefile"
    "--exclude=*.deb"
    "--exclude=*.dsc"
    "--exclude=*.changes"
    "--exclude=*.buildinfo"
    "--exclude=*.ddeb"
    "--exclude=*.tar.*"
    "--exclude=debian"
    "--exclude=.git"
    "--exclude=.gitignore"
)

# Use rsync if available, otherwise use find/cp with exclusions
if command -v rsync >/dev/null 2>&1; then
    verbose "Using rsync for efficient copying with exclusions"
    if [ "$VERBOSE" = "1" ]; then
        rsync -av "${RSYNC_EXCLUDES[@]}" "$SOURCE_DIR/" "$BUILD_DIR/" || {
            error "Failed to copy source files with rsync"
            exit 1
        }
    else
        rsync -a "${RSYNC_EXCLUDES[@]}" "$SOURCE_DIR/" "$BUILD_DIR/" || {
            error "Failed to copy source files with rsync"
            exit 1
        }
    fi
else
    verbose "rsync not available, using find/cp with exclusions"
    # Fallback: use find to copy while excluding build artifacts
    (
        cd "$SOURCE_DIR"
        find . -type f \
            ! -path "./obj-*" \
            ! -path "./build/*" \
            ! -path "./CMakeFiles/*" \
            ! -name "CMakeCache.txt" \
            ! -name "cmake_install.cmake" \
            ! -name "Makefile" \
            ! -name "*.deb" \
            ! -name "*.dsc" \
            ! -name "*.changes" \
            ! -name "*.buildinfo" \
            ! -name "*.ddeb" \
            ! -name "*.tar.*" \
            ! -path "./debian/*" \
            ! -path "./.git/*" \
            ! -name ".gitignore" \
            -exec cp --parents {} "$BUILD_DIR/" \;
    ) || {
        error "Failed to copy source files with find/cp"
        exit 1
    }
fi

verbose "Source files copied successfully, excluding build artifacts"

# Copy debian packaging
log "Adding Debian packaging..."
verbose "Copying debian directory to build location"
if [ "$VERBOSE" = "1" ]; then
    cp -rv "$PACKAGING_DIR/debian" "$BUILD_DIR/" || {
        error "Failed to copy debian packaging"
        exit 1
    }
else
    cp -r "$PACKAGING_DIR/debian" "$BUILD_DIR/" || {
        error "Failed to copy debian packaging"
        exit 1
    }
fi

# Change to build directory and build
log "Building packages..."
verbose "Changing to build directory: $BUILD_DIR"
cd "$BUILD_DIR"

verbose "Starting dpkg-buildpackage"
if [ "$VERBOSE" = "1" ]; then
    dpkg-buildpackage -us -uc || {
        error "Package build failed"
        exit 1
    }
elif [ "$QUIET" = "1" ]; then
    dpkg-buildpackage -us -uc >/dev/null 2>&1 || {
        error "Package build failed"
        exit 1
    }
else
    dpkg-buildpackage -us -uc || {
        error "Package build failed"
        exit 1
    }
fi

# Move packages back to packaging directory
log "Moving packages to packaging directory..."
verbose "Moving package files from $(dirname "$BUILD_DIR") to $PACKAGING_DIR"

# Count files to move
PACKAGE_COUNT=$(ls ../*.deb ../*.dsc ../*.changes ../*.buildinfo ../*.ddeb 2>/dev/null | wc -l || echo "0")
verbose "Found $PACKAGE_COUNT package-related files to move"

if [ "$PACKAGE_COUNT" -gt 0 ]; then
    mv ../*.deb ../*.dsc ../*.changes ../*.buildinfo ../*.ddeb "$PACKAGING_DIR/" 2>/dev/null || true
    verbose "Package files moved successfully"
else
    error "No package files found to move"
fi

# Success message
if [ "$QUIET" != "1" ]; then
    log
    log "Build complete! Packages available in: $PACKAGING_DIR"
    log "Generated files:"

    # List generated files
    FOUND_FILES=$(ls -la "$PACKAGING_DIR"/*.deb "$PACKAGING_DIR"/*.dsc 2>/dev/null || echo "")
    if [ -n "$FOUND_FILES" ]; then
        echo "$FOUND_FILES"
    else
        log "No packages found"
    fi

    if [ "$KEEP_BUILD" = "1" ]; then
        log
        log "Build directory preserved at: $BUILD_DIR"
    fi
fi
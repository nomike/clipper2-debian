# Clipper2 Debian Packaging

This repository contains Debian packaging files for the [Clipper2](https://github.com/AngusJohnson/Clipper2) polygon clipping and offsetting library.

## Overview

This repository provides the necessary files to build Debian packages for Clipper2, allowing easy installation and distribution through standard Debian package management tools.

## Quick Start

### Prerequisites
```bash
sudo apt update
sudo apt install debhelper-compat cmake pkg-config build-essential git
```

### Building Packages

This packaging repository maintains **complete separation** from the source code. You can build packages without modifying the main source directory.

#### Method 1: Using the Makefile (Recommended)

1. **Clone both repositories:**
   ```bash
   git clone <this-repo-url> clipper2-debian
   git clone https://github.com/AngusJohnson/Clipper2.git
   cd clipper2-debian
   ```

2. **Build packages:**
   ```bash
   make packages
   ```

3. **Install packages:**
   ```bash
   make install
   ```

#### Method 2: Using the build script

```bash
cd clipper2-debian
./build-packages.sh ../Clipper2

# With options
./build-packages.sh --help                    # Show help
./build-packages.sh --verbose ../Clipper2     # Verbose output
./build-packages.sh --quiet ../Clipper2       # Quiet mode
./build-packages.sh --keep ../Clipper2        # Keep build directory
```

#### Method 3: Manual build (maintains separation)

```bash
# Create temporary build directory
BUILD_DIR=/tmp/clipper2-build
rm -rf $BUILD_DIR && mkdir -p $BUILD_DIR

# Copy source and packaging
cp -r ../Clipper2/* $BUILD_DIR/
cp -r debian $BUILD_DIR/

# Build packages
cd $BUILD_DIR && dpkg-buildpackage -us -uc

# Move packages back to packaging directory
mv ../*.deb ../*.dsc ../*.changes ../clipper2-debian/

# Clean up
rm -rf $BUILD_DIR
```

### Additional Commands

```bash
# Check package quality
make check

# Clean build artifacts
make clean

# Use custom source location
make SOURCE_DIR=/path/to/Clipper2 packages
```

## Generated Packages

- **`libclipper2-1`** - Runtime shared library package (~100KB)
- **`libclipper2-dev`** - Development headers and CMake integration (~28KB)

## Package Features

✅ **Standards Compliance:** Debian Policy 4.6.2, debhelper compat 13
✅ **Multi-architecture:** Full `Multi-Arch: same` support
✅ **Integration:** CMake `find_package()` and pkg-config support
✅ **Variants:** Both Clipper2 and Clipper2Z (Z-coordinate) libraries
✅ **Quality:** Lintian-clean with proper dependencies

## Usage After Installation

### With CMake:
```cmake
find_package(Clipper2 REQUIRED)
target_link_libraries(your_target Clipper2::Clipper2)
```

### With pkg-config:
```bash
g++ -o myapp main.cpp $(pkg-config --cflags --libs Clipper2)
```

## Documentation

See [DEBIAN_PACKAGING.md](DEBIAN_PACKAGING.md) for comprehensive documentation including:
- Detailed build instructions
- Package contents and structure
- Usage examples
- Troubleshooting guide

## Repository Structure

```
debian/
├── control              # Package metadata and dependencies
├── rules               # Build rules (executable)
├── changelog           # Version history
├── copyright          # License information
├── source/format      # Source format specification
├── *.install         # File installation lists
└── README.Debian      # Package-specific documentation
```

## Upstream Source

- **Upstream:** https://github.com/AngusJohnson/Clipper2
- **Documentation:** https://www.angusj.com/clipper2/Docs/Overview.htm
- **License:** Boost Software License 1.0

## Contributing

1. Test changes with `dpkg-buildpackage -us -uc`
2. Verify quality with `lintian ../libclipper2-*.deb`
3. Follow [Debian Policy](https://www.debian.org/doc/debian-policy/)
4. Update version in `debian/changelog` for new releases

## License

The Debian packaging files are released under the same Boost Software License 1.0 as the upstream Clipper2 library.
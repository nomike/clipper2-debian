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

**⚠️ Important:** The packaging must be built from within the main Clipper2 source directory, not from this packaging repository.

1. **Clone this repository and the upstream source:**
   ```bash
   git clone <this-repo-url> clipper2-debian
   git clone https://github.com/AngusJohnson/Clipper2.git
   ```

2. **Copy packaging files to source and build:**
   ```bash
   cp -r clipper2-debian/debian Clipper2/
   cd Clipper2
   dpkg-buildpackage -us -uc
   ```

3. **Install the packages:**
   ```bash
   cd ..
   sudo dpkg -i libclipper2-1_*.deb libclipper2-dev_*.deb
   ```

### Quick One-Liner Build
```bash
# From the clipper2-debian directory:
cp -r debian ../Clipper2/ && cd ../Clipper2 && dpkg-buildpackage -us -uc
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
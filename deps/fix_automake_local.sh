#!/bin/bash
# Fix MPFR automake-1.16 requirement by reconfiguring with --disable-maintainer-mode
# This prevents MPFR from trying to regenerate autotools files

set -e

DEPS_BUILD_DIR="/home/guy/tmp/SuperSlicer/deps/build"
MPFR_DIR="$DEPS_BUILD_DIR/dep_MPFR-prefix/src/dep_MPFR"
DESTDIR="$DEPS_BUILD_DIR/destdir/usr/local"

echo "=== MPFR Automake Fix Script ==="
echo "Current automake version:"
automake --version | head -1
echo ""

if [ ! -d "$MPFR_DIR" ]; then
    echo "Error: MPFR directory not found at $MPFR_DIR"
    echo "Make sure you've run cmake in the deps/build directory first"
    exit 1
fi

if [ ! -d "$DESTDIR" ]; then
    echo "Error: Destination directory not found at $DESTDIR"
    echo "Make sure GMP has been built first"
    exit 1
fi

echo "Reconfiguring MPFR with --disable-maintainer-mode..."
echo ""

cd "$MPFR_DIR"

# Clean any previous build
make clean 2>/dev/null || true

# Reconfigure with --disable-maintainer-mode to prevent autotools regeneration
./configure \
    --prefix="$DESTDIR" \
    --with-gmp="$DESTDIR" \
    --disable-maintainer-mode

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Success! MPFR reconfigured"
    echo ""
    echo "Now building and installing MPFR..."
    echo ""
    
    # Build MPFR
    make -j$(nproc)
    
    # Install MPFR
    make install
    
    # Mark as complete for CMake
    touch "$DEPS_BUILD_DIR/dep_MPFR-prefix/src/dep_MPFR-stamp/dep_MPFR-build"
    touch "$DEPS_BUILD_DIR/dep_MPFR-prefix/src/dep_MPFR-stamp/dep_MPFR-install"
    
    echo ""
    echo "✓ MPFR built and installed successfully!"
    echo ""
    echo "You can now continue building with:"
    echo "  cd $DEPS_BUILD_DIR"
    echo "  make -j\$(nproc)"
else
    echo "✗ Failed to reconfigure MPFR"
    exit 1
fi

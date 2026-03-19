# MPFR Automake Fix for SuperSlicer

## The Problem

When building SuperSlicer dependencies on systems with automake 1.17 (or newer), the MPFR dependency fails to build with errors like:

```
automake-1.16: command not found
```

or

```
version mismatch. This is Automake 1.17, but the definition used by this AM_INIT_AUTOMAKE comes from Automake 1.16.5
```

This happens because MPFR's build system was generated with automake 1.16.5, and when make detects that source files are newer than generated files, it tries to regenerate them using `automake-1.16`, which doesn't exist.

## The Solution

The fix is to reconfigure MPFR with `--disable-maintainer-mode`, which tells the build system to never try to regenerate autotools files, even if timestamps suggest they're out of date.

## How to Build

### Option 1: Automated Build Script (Recommended)

Simply run the build script from the deps directory:

```bash
cd /home/guy/tmp/SuperSlicer/deps
./build.sh
```

This script will:
1. Configure cmake with GTK3 support
2. Start building dependencies
3. Detect the MPFR automake issue automatically
4. Apply the fix
5. Continue building remaining dependencies

### Option 2: Manual Build

If you prefer to build manually or the automated script fails:

```bash
# 1. Configure cmake
cd /home/guy/tmp/SuperSlicer/deps/build
cmake .. -DDEP_WX_GTK3=ON

# 2. Start building (will fail at MPFR)
make -j$(nproc)

# 3. Apply the MPFR fix
cd /home/guy/tmp/SuperSlicer/deps
./fix_automake_local.sh

# 4. Continue building
cd build
make -j$(nproc)
```

## What the Fix Does

The `fix_automake_local.sh` script:

1. Cleans any previous MPFR build
2. Reconfigures MPFR with:
   - `--disable-maintainer-mode`: Prevents autotools regeneration
   - `--with-gmp`: Points to the GMP library built earlier
   - `--prefix`: Sets the installation directory
3. Builds MPFR with `make -j$(nproc)`
4. Installs MPFR with `make install`
5. Marks the build as complete for CMake

## Files

- `build.sh` - Automated build script that handles everything
- `fix_automake_local.sh` - Manual fix script for MPFR
- `AUTOMAKE_FIX_README.md` - This documentation

## Building SuperSlicer After Dependencies

Once dependencies are built, you can build SuperSlicer itself:

```bash
cd /home/guy/tmp/SuperSlicer
mkdir -p build
cd build
cmake .. \
    -DSLIC3R_STATIC=1 \
    -DSLIC3R_GTK=3 \
    -DSLIC3R_PCH=OFF \
    -DCMAKE_PREFIX_PATH=/home/guy/tmp/SuperSlicer/deps/build/destdir/usr/local
make -j$(nproc)
```

## Troubleshooting

### "MPFR directory not found"
Make sure you've run cmake in the deps/build directory first.

### "Destination directory not found" 
Make sure GMP has been built successfully before running the fix script.

### Build fails at a different dependency
Check the build.log file in the deps/build directory for error details.

## Technical Details

This issue occurs because:
1. MPFR's tarball contains pre-generated autotools files (configure, Makefile.in, etc.)
2. These were generated with automake 1.16.5
3. When unpacked, some source files (.am files) may have newer timestamps than generated files
4. Make sees this and tries to regenerate using `automake-1.16`
5. Modern systems have automake 1.17+, so `automake-1.16` doesn't exist

The `--disable-maintainer-mode` flag tells the build system "I'm not a maintainer, don't try to regenerate anything even if timestamps look wrong", which is exactly what we want for a distribution build.

#!/bin/bash
# Fix for MPFR requiring automake-1.16 when we have a newer version
# This creates a temporary symlink to allow the build to proceed

set -e

echo "=== Automake Fix Script ==="
echo "Current automake version:"
automake --version | head -1

# Check if we have sudo access
if ! sudo -n true 2>/dev/null; then
    echo ""
    echo "This script needs sudo access to create a symlink in /usr/bin"
    echo "You'll be prompted for your password."
fi

# Create the symlink
echo ""
echo "Creating symlink: /usr/bin/automake-1.16 -> /usr/bin/automake"
sudo ln -sf /usr/bin/automake /usr/bin/automake-1.16

# Verify it works
if command -v automake-1.16 &> /dev/null; then
    echo "✓ Success! automake-1.16 is now available"
    automake-1.16 --version | head -1
else
    echo "✗ Failed to create automake-1.16"
    exit 1
fi

echo ""
echo "You can now run: make -j\$(nproc)"
echo ""
echo "Note: To remove the symlink later, run:"
echo "  sudo rm /usr/bin/automake-1.16"

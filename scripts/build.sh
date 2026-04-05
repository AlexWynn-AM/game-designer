#!/bin/bash
# Build a Roblox place file from source
# Usage: ./scripts/build.sh [project-dir] [output-file]

set -euo pipefail

PROJECT_DIR="${1:-.}"
OUTPUT="${2:-$PROJECT_DIR/build/game.rbxl}"

# Create build directory
mkdir -p "$(dirname "$OUTPUT")"

# Install packages if needed
if [ -f "$PROJECT_DIR/wally.toml" ] && [ ! -d "$PROJECT_DIR/Packages" ]; then
    echo "Installing Wally packages..."
    cd "$PROJECT_DIR" && wally install && cd -
fi

echo "Building $OUTPUT..."
rojo build "$PROJECT_DIR" -o "$OUTPUT"

echo "Build complete: $OUTPUT"
echo "Size: $(du -h "$OUTPUT" | cut -f1)"

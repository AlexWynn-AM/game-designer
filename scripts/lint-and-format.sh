#!/bin/bash
# Run linting and formatting on a Roblox project
# Usage: ./scripts/lint-and-format.sh [project-dir]

set -euo pipefail

PROJECT_DIR="${1:-.}"

echo "=== Formatting with StyLua ==="
if command -v stylua &> /dev/null; then
    stylua "$PROJECT_DIR/src/" --check 2>&1 || {
        echo "Formatting issues found. Auto-fixing..."
        stylua "$PROJECT_DIR/src/"
        echo "Done."
    }
else
    echo "StyLua not found. Install with: rokit install"
fi

echo ""
echo "=== Linting with Selene ==="
if command -v selene &> /dev/null; then
    selene "$PROJECT_DIR/src/"
else
    echo "Selene not found. Install with: rokit install"
fi

echo ""
echo "=== Done ==="

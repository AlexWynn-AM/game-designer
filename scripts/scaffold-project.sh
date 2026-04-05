#!/bin/bash
# Scaffold a new Roblox game project from the template
# Usage: ./scripts/scaffold-project.sh <project-name> [target-dir]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/../templates/rojo-project"

PROJECT_NAME="${1:?Usage: scaffold-project.sh <project-name> [target-dir]}"
TARGET_DIR="${2:-$(pwd)/$PROJECT_NAME}"

if [ -d "$TARGET_DIR" ]; then
    echo "Error: Directory $TARGET_DIR already exists"
    exit 1
fi

echo "Scaffolding Roblox project: $PROJECT_NAME"
echo "Target: $TARGET_DIR"

# Copy template
cp -r "$TEMPLATE_DIR" "$TARGET_DIR"

# Replace placeholder name in project files
if [[ "$OSTYPE" == "darwin"* ]]; then
    find "$TARGET_DIR" -type f -name "*.json" -exec sed -i '' "s/MyGame/$PROJECT_NAME/g" {} +
    find "$TARGET_DIR" -type f -name "*.toml" -exec sed -i '' "s/my-game/$PROJECT_NAME/g" {} +
else
    find "$TARGET_DIR" -type f -name "*.json" -exec sed -i "s/MyGame/$PROJECT_NAME/g" {} +
    find "$TARGET_DIR" -type f -name "*.toml" -exec sed -i "s/my-game/$PROJECT_NAME/g" {} +
fi

# Initialize git
cd "$TARGET_DIR"
git init
git add -A
git commit -m "Initial scaffold from game-designer template"

echo ""
echo "Project scaffolded successfully!"
echo ""
echo "Next steps:"
echo "  cd $TARGET_DIR"
echo "  rokit install           # Install toolchain (rojo, selene, stylua, wally)"
echo "  wally install           # Install Luau packages"
echo "  rojo serve              # Start syncing to Roblox Studio"
echo ""
echo "Or to build a place file:"
echo "  rojo build -o game.rbxl"

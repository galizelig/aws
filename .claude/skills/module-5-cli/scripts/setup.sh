#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
DEST="$REPO_ROOT/cli"

mkdir -p "$DEST"
cp "$SCRIPT_DIR/scaffold/cli.py" "$DEST/"
cp "$SCRIPT_DIR/scaffold/requirements.txt" "$DEST/" 2>/dev/null || true

# Copy test
mkdir -p "$REPO_ROOT/tests"
cp "$SCRIPT_DIR/scaffold/test_module_5.py" "$REPO_ROOT/tests/"

# Install dependencies
source "$REPO_ROOT/.venv/bin/activate"
if [ -f "$DEST/requirements.txt" ]; then
    uv pip install -r "$DEST/requirements.txt"
fi

# Append test target to Makefile
if ! grep -q "test_module_5" "$REPO_ROOT/Makefile" 2>/dev/null; then
    cat >> "$REPO_ROOT/Makefile" << 'EOF'

.PHONY: test_module_5
test_module_5:
	$(PYTHON) tests/test_module_5.py
EOF
fi

echo "✓ Module 5 setup complete"
echo "  Test: make test_module_5"

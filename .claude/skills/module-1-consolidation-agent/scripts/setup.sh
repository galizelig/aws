#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
DEST="$REPO_ROOT/agent_code/consolidation_agent"

mkdir -p "$DEST"
cp -r "$SCRIPT_DIR/scaffold/consolidation_agent.py" "$DEST/"
cp -r "$SCRIPT_DIR/scaffold/requirements.txt" "$DEST/"
cp -r "$SCRIPT_DIR/scaffold/Dockerfile" "$DEST/"

# Copy test
mkdir -p "$REPO_ROOT/tests"
cp "$SCRIPT_DIR/scaffold/test_module_1.py" "$REPO_ROOT/tests/"

# Install dependencies
source "$REPO_ROOT/.venv/bin/activate"
uv pip install -r "$DEST/requirements.txt"

# Append test target to Makefile
if ! grep -q "test_module_1" "$REPO_ROOT/Makefile" 2>/dev/null; then
    cat >> "$REPO_ROOT/Makefile" << 'EOF'

.PHONY: test_module_1
test_module_1:
	$(PYTHON) tests/test_module_1.py
EOF
fi

echo "✓ Module 1 setup complete"
echo "  Test: make test_module_1"

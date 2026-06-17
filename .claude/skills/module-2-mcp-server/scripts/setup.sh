#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
DEST="$REPO_ROOT/agent_code/kyc_tools"

mkdir -p "$DEST"
cp "$SCRIPT_DIR/scaffold/mcp_server.py" "$DEST/"
cp "$SCRIPT_DIR/scaffold/requirements.txt" "$DEST/"
cp "$SCRIPT_DIR/scaffold/Dockerfile" "$DEST/"
cp "$REPO_ROOT/sample_data/sources/kyc_data.db" "$DEST/kyc_data.db"

# Copy test
mkdir -p "$REPO_ROOT/tests"
cp "$SCRIPT_DIR/scaffold/test_module_2.py" "$REPO_ROOT/tests/"

# Install dependencies
source "$REPO_ROOT/.venv/bin/activate"
uv pip install -r "$DEST/requirements.txt"

# Append test target to Makefile
if ! grep -q "test_module_2" "$REPO_ROOT/Makefile" 2>/dev/null; then
    cat >> "$REPO_ROOT/Makefile" << 'EOF'

.PHONY: test_module_2
test_module_2:
	$(PYTHON) tests/test_module_2.py
EOF
fi

echo "✓ Module 2 setup complete"
echo "  Test: make test_module_2"

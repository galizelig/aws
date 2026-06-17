#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
DEST="$REPO_ROOT/terraform"

mkdir -p "$DEST"
cp "$SCRIPT_DIR/scaffold/terraform/main.tf" "$DEST/main.tf"
cp "$SCRIPT_DIR/scaffold/terraform/variables.tf" "$DEST/variables.tf"
cp "$SCRIPT_DIR/scaffold/terraform/outputs.tf" "$DEST/outputs.tf"
cp -r "$SCRIPT_DIR/scaffold/terraform/modules" "$DEST/"

# Copy test
mkdir -p "$REPO_ROOT/tests"
cp "$SCRIPT_DIR/scaffold/test_module_4.py" "$REPO_ROOT/tests/"

# Install test dependencies
source "$REPO_ROOT/.venv/bin/activate"
uv pip install boto3 rich httpx

# Append test target to Makefile
if ! grep -q "test_module_4" "$REPO_ROOT/Makefile" 2>/dev/null; then
    cat >> "$REPO_ROOT/Makefile" << 'EOF'

.PHONY: test_module_4
test_module_4:
	$(PYTHON) tests/test_module_4.py
EOF
fi

echo "✓ Terraform scaffold copied to $DEST"
echo ""
echo "Running terraform init..."
cd "$DEST"
terraform init

echo ""
echo "✓ Module 4 setup complete"
echo "  Test: make test_module_4"

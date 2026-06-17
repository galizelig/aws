#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"

# Doc Extraction Agent
DEST="$REPO_ROOT/agent_code/doc_extraction_agent"
mkdir -p "$DEST"
cp -r "$SCRIPT_DIR/scaffold/doc_extraction_agent/." "$DEST/"
echo "  → doc_extraction_agent"

# KYC Agent
DEST="$REPO_ROOT/agent_code/kyc_agent"
mkdir -p "$DEST"
cp -r "$SCRIPT_DIR/scaffold/kyc_agent/." "$DEST/"
echo "  → kyc_agent"

# Property Research Agent
DEST="$REPO_ROOT/agent_code/property_research_agent"
mkdir -p "$DEST"
cp -r "$SCRIPT_DIR/scaffold/property_research_agent/." "$DEST/"
echo "  → property_research_agent"

# Copy test
mkdir -p "$REPO_ROOT/tests"
cp "$SCRIPT_DIR/scaffold/test_module_3.py" "$REPO_ROOT/tests/"

# Install dependencies
source "$REPO_ROOT/.venv/bin/activate"
uv pip install -r "$REPO_ROOT/agent_code/doc_extraction_agent/requirements.txt"
uv pip install -r "$REPO_ROOT/agent_code/kyc_agent/requirements.txt"
uv pip install -r "$REPO_ROOT/agent_code/property_research_agent/requirements.txt"

# Append test target to Makefile
if ! grep -q "test_module_3" "$REPO_ROOT/Makefile" 2>/dev/null; then
    cat >> "$REPO_ROOT/Makefile" << 'EOF'

.PHONY: test_module_3
test_module_3:
	$(PYTHON) tests/test_module_3.py
EOF
fi

echo ""
echo "✓ Module 3 setup complete"
echo "  Test: make test_module_3"

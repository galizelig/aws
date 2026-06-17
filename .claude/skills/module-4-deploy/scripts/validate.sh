#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
TERRAFORM_DIR="$REPO_ROOT/terraform"

if [ ! -d "$TERRAFORM_DIR/.terraform" ]; then
    echo "Error: terraform not initialized. Run setup.sh first."
    exit 1
fi

cd "$TERRAFORM_DIR"

echo "Running terraform validate..."
terraform validate

echo ""
echo "Running terraform plan (summary)..."
terraform plan -no-color 2>&1 | tail -5

echo ""
echo "✓ Validation complete. Run 'cd terraform && terraform apply' to deploy."

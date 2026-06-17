#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
TERRAFORM_DIR="$REPO_ROOT/terraform"

if [ ! -d "$TERRAFORM_DIR" ]; then
    echo "Error: terraform directory not found at $TERRAFORM_DIR"
    exit 1
fi

echo "Destroying all workshop infrastructure..."
cd "$TERRAFORM_DIR"

# Empty S3 buckets before destroy (terraform cannot delete non-empty buckets)
BUCKETS=$(terraform output -json 2>/dev/null | python3 -c "
import json,sys
o=json.load(sys.stdin)
print(o.get('s3_bucket_name',{}).get('value',''))
" 2>/dev/null || true)

# Fallback: find buckets by known prefix in state
if [ -z "$BUCKETS" ]; then
    BUCKETS=$(terraform state list 2>/dev/null | grep aws_s3_bucket | while read r; do
        terraform state show "$r" 2>/dev/null | grep '^\s*bucket\s*=' | awk -F'"' '{print $2}'
    done || true)
fi

for BUCKET in $BUCKETS; do
    if [ -n "$BUCKET" ]; then
        echo "Emptying S3 bucket: $BUCKET"
        aws s3 rm "s3://$BUCKET" --recursive --quiet || true
    fi
done

terraform destroy -auto-approve

echo ""
echo "✓ All resources destroyed successfully."

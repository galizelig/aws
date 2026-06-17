---
name: module-6-cleanup
description: Destroy all workshop infrastructure with terraform destroy. Use when the workshop is complete and resources should be removed.
---

# Module 6: Cleanup

## Overview

This module destroys all AWS resources created during the workshop.

## Workflow

### Step 1 — Explain what will be destroyed

The following resources will be permanently removed:
- 5 AgentCore runtimes (consolidation, kyc, kyc_tools, doc_extraction, property_research)
- 5 ECR repositories and container images
- 5 CodeBuild projects and source S3 buckets
- Cognito User Pool and app client
- OAuth2 credential provider
- S3 artifacts bucket and contents
- Secrets Manager secret
- All associated IAM roles and policies

### Step 2 — Confirm with user

**Ask explicitly**: "This will destroy all workshop infrastructure. Are you sure you want to proceed? (yes/no)"

Do NOT proceed unless the user confirms.

### Step 3 — Run cleanup

```bash
scripts/cleanup.sh
```

The script automatically empties all S3 buckets before running `terraform destroy`. This is necessary because the property research agent uploads replay GIFs to S3, and Terraform cannot delete non-empty buckets even when `force_destroy = true` is set.

### Step 4 — Verify

After completion, confirm:
- Did `terraform destroy` complete without errors?
- Workshop cleanup is complete.

---
name: module-4-deploy
description: Deploy all agents and tools to AWS using Terraform. Provisions Cognito, OAuth2, ECR, CodeBuild, AgentCore runtimes, and S3. Use when deploying the workshop infrastructure.
---

# Module 4: Terraform Deployment

## Overview

This module deploys the full workshop infrastructure to AWS: Cognito for auth, OAuth2 credential provider, ECR repositories, Docker image builds via CodeBuild, AgentCore runtimes for all agents, and an S3 bucket for artifacts.

## Workflow

### Step 1 — Run setup

```bash
scripts/setup.sh
```

This copies the terraform scaffold into `terraform/` and runs `terraform init`.

### Step 2 — Explain the infrastructure

Show the user the architecture:

| Component | Purpose |
|-----------|---------|
| Cognito User Pool | OAuth2 token issuer for MCP server auth |
| OAuth2 Credential Provider | AgentCore M2M token acquisition |
| S3 Bucket | Property research artifacts (screenshots, code) |
| Docker Builds (CodeBuild) | Builds and pushes 5 container images to ECR |
| AgentCore Runtimes (5) | Hosts each agent/tool as a managed endpoint |
| AgentCore Observability | CloudWatch metrics, logs, and X-Ray tracing |
| Secrets Manager | Stores OAuth2 client credentials |
| IAM Roles | Per-runtime permissions (ECR, Bedrock, S3, tools) |

### Step 3 — Validate

```bash
scripts/validate.sh
```

This runs `terraform validate` and shows a summary of resources to be created.

### Step 4 — Deploy

Ask the user to confirm, then guide them to run:

```bash
cd terraform && terraform apply
```

This will take 10-15 minutes (CodeBuild image builds are the bottleneck).

### Step 5 — Generate .env

After apply completes:
generate a `.env` with all agent ARNs from terraform outputs.

### Step 6 — Validate agent invocations

Test each deployed agent to confirm they're working. Note: agents that use OAuth2 (KYC agent) require the `runtimeUserId` parameter, and all invocations need an extended read timeout due to cold starts.

```python
import boto3, json
from botocore.config import Config

client = boto3.client('bedrock-agentcore', region_name='us-east-1', config=Config(read_timeout=300))

# Doc Extraction Agent (no runtimeUserId needed)
resp = client.invoke_agent_runtime(
    agentRuntimeArn=DOC_EXTRACTION_AGENT_ARN,
    qualifier='DEFAULT',
    payload=json.dumps({'image_b64': '<base64_png>'}).encode()
)

# KYC Agent (requires runtimeUserId for OAuth2 M2M flow)
resp = client.invoke_agent_runtime(
    agentRuntimeArn=KYC_AGENT_ARN,
    qualifier='DEFAULT',
    payload=json.dumps({'input': 'Research applicant William Mcgee'}).encode(),
    runtimeUserId='workshop-user'
)

# Consolidation Agent (no runtimeUserId needed)
resp = client.invoke_agent_runtime(
    agentRuntimeArn=CONSOLIDATION_AGENT_ARN,
    qualifier='DEFAULT',
    payload=json.dumps({'kyc_data': '...', 'doc_data': '...', 'property_data': '...'}).encode()
)

# Property Research Agent (async — returns task_id, poll for results)
resp = client.invoke_agent_runtime(
    agentRuntimeArn=PROPERTY_RESEARCH_AGENT_ARN,
    qualifier='DEFAULT',
    payload=json.dumps({'address': '2928 Coast Line Ct, Las Vegas, NV 89117'}).encode()
)
```

Key notes:
- **`runtimeUserId`**: Required for agents that use `@requires_access_token` (KYC agent). This triggers the workload identity flow for OAuth2 M2M token acquisition.
- **`Config(read_timeout=300)`**: AgentCore runtimes cold-start on first invocation (~3s). Use a 5-minute timeout.
- **Response parsing**: `result = json.loads(resp['response'].read())`


### Step 7 — Confirm

Ask the user:
- Did `terraform apply` complete without errors?
- Does `.env` contain all agent ARNs?
- Do all agent invocations return valid responses?
- Ready to proceed to Module 5 (CLI)?

### Validate

Run the deployment validation test:

```bash
make test_module_4
```

This checks terraform outputs and health-checks each deployed agent.

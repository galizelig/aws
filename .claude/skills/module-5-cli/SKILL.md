---
name: module-5-cli
description: Build a Python Rich Live TUI that orchestrates the full KYC pipeline — PDF extraction, parallel agent invocations, consolidation, and real-time display. Use when building the CLI interface.
---

# Module 5: Rich TUI CLI

## Overview

This module creates a Python CLI using Rich Live that orchestrates the entire KYC pipeline: reads a PDF, invokes the document extraction agent, runs KYC and property research agents in parallel, consolidates results, and displays everything in real-time updating panels.

## Workflow

### Step 1 — Run setup

```bash
scripts/setup.sh
```

This copies the CLI scaffold into `cli/` and installs dependencies.

### Step 2 — Explain the orchestration flow

Show the user the pipeline:

1. **Read PDF** → Load `typst_templates/sample_documents.pdf` as base64
2. **Doc Extraction** → Invoke agent, get applicant name + property address
3. **Parallel Research** → Invoke KYC agent + property research agent concurrently
4. **Consolidation** → Pass all results to consolidation agent
5. **Display** → Rich panels show each stage's output

### Step 3 — Show the Rich Live panel layout

The TUI uses a `Layout` with four panels updating concurrently:

| Panel | Content |
|-------|---------|
| Document Extraction | Extracted fields from PDF pages |
| KYC Research | Credit, income, lien findings |
| Property Research | Property details from Clark County |
| Recommendation | Final consolidation agent output |

Each panel shows a spinner while its agent is running, then renders results.

### Step 4 — Explain agent invocation

Agents are invoked via the `bedrock-agentcore` SDK using ARNs from `.env`:

```python
from bedrock_agentcore.client import BedrockAgentCoreClient
client = BedrockAgentCoreClient()
response = client.invoke(agent_arn=arn, payload=payload)
```

### Step 5 — Confirm

Ask the user:
- Does `.env` exist with all agent ARNs (from Module 4)?
- Is the panel layout appropriate?
- Ready to test the full pipeline?

### Validate

Run the end-to-end CLI test:

```bash
make test_module_5
```

This runs the full pipeline against deployed agents and verifies output.

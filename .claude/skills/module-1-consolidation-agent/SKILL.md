---
name: module-1-consolidation-agent
description: Deploy a consolidation agent that receives KYC, document, and property data from other agents and produces a mortgage recommendation. Use when building the first agent in the workshop.
---

# Module 1: Consolidation Agent

## Overview

This module deploys the consolidation agent — the final step in the KYC pipeline. It receives outputs from three other agents (KYC research, document extraction, property research) and produces a unified mortgage recommendation.

## Workflow

### Step 1 — Run setup script
Note: Scripts are located in the script directory (e.g `.claude/skills/module-1-consolidation-agent/scripts`)

```bash
scripts/setup.sh
```

This copies the scaffold into `agent_code/consolidation_agent/`.

### Step 2 — Explain the architecture

The agent uses two key components:

- **`strands.Agent`** — The LLM agent framework that handles conversation, tool use, and structured output
- **`BedrockAgentCoreApp`** — The runtime wrapper that registers the agent as an HTTP endpoint on AWS Bedrock AgentCore

The entrypoint function receives a JSON payload and returns a JSON response.

### Step 3 — Show the tools

The agent has two tools for distance verification:

| Tool | Purpose |
|------|---------|
| `geocode_address(address)` | Calls Nominatim API to get lat/lon for an address |
| `calculate_distance(lat1, lon1, lat2, lon2)` | Haversine formula, returns distance in miles |

The agent uses these to verify the applicant's work location is within 30 miles of the mortgage property — a requirement for primary residence loans.

Ask: Are these tool definitions clear? Should the distance threshold be different?

### Step 4 — Show the system prompt

Display the contents of `CONSOLIDATION_AGENT_PROMPT` from `consolidation_agent.py` to the user. Ask:
- Does this prompt cover the right analysis dimensions?
- Should any sections be added or removed?

### Step 5 — Explain the payload structure

| Field | Source | Description |
|-------|--------|-------------|
| `kyc_data` | KYC Research Agent | Credit score, employment, liens |
| `doc_data` | Doc Extraction Agent | Extracted W2, paystub, ID data |
| `property_data` | Property Research Agent | Property details, assessed value |

### Step 5 — Confirm

Prompt the user:
- Direct the user to explore `agent_code/consolidation_agent/` and ask if they have any questions about the code structure or logic.
- Inform the user to let you know once they are ready to proceed to the next module.
- Explain that the user can test the module by running the make command shown below.

### Validate

Run the test to verify the agent works:

```bash
make test_module_1
```

Set `TEST_MODE=local` for local uvicorn testing or `TEST_MODE=remote` after deployment. This should be set by you the Agent as part of the make target.

---
name: module-3-research-agents
description: Build three research agents — document extraction (BAML), KYC research (MCP client), and property research (browser + code interpreter). Use when building the agent layer of the workshop.
---

# Module 3: Research & Extraction Agents

## Overview

This module creates three agents that gather data for the consolidation agent:
1. **Document Extraction** — Classifies and extracts structured data from PDF pages using BAML
2. **KYC Research** — Queries the MCP server (Module 2) for credit, income, property, and lien data
3. **Property Research** — Uses a browser and code interpreter to look up Clark County NV property records

## Workflow

### Step 1 — Run setup

```bash
scripts/setup.sh
```

This copies all three agent scaffolds into `agent_code/`.

### Step 2 — Document Extraction Agent

Explain to the user:
- Uses **Strands multimodal input** with `ContentBlock` image types for vision
- Uses **Pydantic structured output** for type-safe extraction
- `pdfplumber` renders each PDF page to a PNG image
- A classification agent identifies page type (MortgageApplication, W2Form, PayStub, DriverLicense, Unknown)
- An extraction agent extracts typed fields using the appropriate Pydantic model
- Show and explain the Pydantic models used to define the extraction schema (`MortgageApplication`, `W2Form`, `PayStub`, `DriverLicense`) 

### Step 3 — KYC Research Agent

Explain to the user:
- Connects to the MCP server (Module 2) via streamable-HTTP without Auth (for simplicity in this module) — to be secured in Module 4 (deployment)
- Uses OAuth2 M2M flow via `@requires_access_token` decorator for authentication - to be covered in Module 4 (deployment)
- The `MCPClient` discovers available tools, then passes them to the Strands Agent
- Show and explain the system prompt `KYC_RESEARCH_AGENT_PROMPT`

### Step 4 — Property Research Agent

Explain to the user:
- Uses `AgentCoreBrowser` to navigate Clark County NV assessor website
- Uses `AgentCoreCodeInterpreter` for calculations (e.g., annual tax)
- Runs as an async task — returns `task_id` immediately, caller polls for results
- Show the `PROPERTY_RESEARCH_PROMPT` — ask if the property fields are sufficient

### Step 5 — Confirm

Prompt the user:
- Explore the agent implementations in `agent_code/`
- Ask if they have any questions on the pydantic models, system prompts, and tool configurations
- Explain that the user can test the module by running the make command shown below.

### Validate

Run the test to verify all research agents:

```bash
make test_module_3
```

Set `TEST_MODE=local` for local testing (doc extraction + KYC only) or `TEST_MODE=remote` for all three agents.

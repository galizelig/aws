---
name: module-2-mcp-server
description: Build an MCP server backed by SQLite FTS5 for KYC data lookup. Use when building the data tools layer of the workshop.
---

# Module 2: MCP Server (SQLite FTS5)

## Overview

This module creates a FastMCP server exposing four KYC search tools over SQLite FTS5 full-text search. The server runs as a container on AWS Bedrock AgentCore using the MCP protocol.

## Workflow

### Step 1 — Run setup

```bash
scripts/setup.sh
```

Copies the scaffold into `agent_code/kyc_tools/` and places `kyc_data.db` there.

### Step 2 — Explain FastMCP tool definitions

Each tool is a Python function decorated with `@mcp.tool()`. FastMCP auto-generates the MCP tool schema from the function signature and docstring. The four tools are:

| Tool | Searches | FTS5 Columns |
|------|----------|--------------|
| `search_credit_reports` | Credit score, tradelines | full_legal_name, primary_address |
| `search_income_verification` | Employer, salary | employee_name |
| `search_property_records` | Property ownership | owner_name_on_deed, property_address |
| `search_lien_records` | Outstanding liens | debtor_name, debtor_address |

### Step 3 — Validate the FTS5 query pattern

Show the user the core query pattern:

```sql
SELECT t.* FROM credit_reports t
JOIN credit_reports_fts fts ON t.rowid = fts.rowid
WHERE credit_reports_fts MATCH '"William Mcgee"'
ORDER BY bm25(credit_reports_fts) LIMIT 5
```

Explain that the trigram tokenizer enables fuzzy substring matching using the full text search functionality.

### Step 4 — Explain MCP protocol with AgentCore

- AgentCore registers this server with `server_protocol = "MCP"` and port **8000**
- The KYC agent connects via streamable-HTTP with OAuth2 bearer token
- Tool calls arrive as JSON-RPC `tools/call` requests
- The database is copied to `/tmp` at startup (AgentCore has a read-only filesystem)

### Step 5 — Confirm

Prompt the user:
- Direct them to the `agent_code/kyc_tools/` directory to review the code
- Explain the reasoning for creating specific tools rather than a general text-to-sql tool (hint: security, control, and abstraction)
- Explain that the user can test the module by running the make command shown below.

### Validate

Run the test to verify all MCP tools return data:

```bash
make test_module_2
```

Set `TEST_MODE=local` for local FastMCP testing or `TEST_MODE=remote` after deployment.

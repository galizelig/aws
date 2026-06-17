---
name: module-6-enhancements
description: Enhance agents with MCP-based geocoding (replacing inline tool) and AgentCore Memory for regulatory compliance. No scaffold — agent refactors existing code.
---

# Module 6: Enhancements

## Overview

This module adds two enhancements to the deployed agents:
1. **MCP Refactoring** — Replace the consolidation agent's inline `geocode_address` Strands tool with the AgentCore Gateway MCP endpoint, making geocoding reusable and framework-agnostic.
2. **AgentCore Memory** — Add short-term memory persistence to all agents for regulatory compliance (conversation audit trail).

No setup script is needed — the agent refactors existing code in `agent_code/`.

## Workflow

### Step 1 — Explain the MCP refactoring rationale

The consolidation agent's `geocode_address` tool is currently a Strands `@tool`-decorated Python function — tightly coupled to the Strands framework and only usable by that specific agent. The AgentCore Gateway already exposes the same Nominatim geocoding API as an MCP tool (`searchAddress`). By switching to the MCP client, the geocoding capability becomes:
- Framework-agnostic (any MCP client can use it)
- Reusable across agents without code duplication
- Centrally managed (auth, rate limiting, monitoring via Gateway)

### Step 2 — Refactor consolidation agent to use Gateway MCP

The Gateway MCP URL is available from terraform output: `geocoding_gateway_url`

**Changes to `agent_code/consolidation_agent/consolidation_agent.py`:**
1. Remove the `geocode_address` tool function and `requests` import
2. Add `@requires_access_token` to obtain an OAuth2 token for the Gateway
3. Add an MCP client that connects to the Gateway URL with the Bearer token
4. Use the `searchAddress` MCP tool (auto-generated from the OpenAPI spec) for geocoding
5. Keep `calculate_distance` as a local `@tool` — it's pure math, no need for MCP

**Refactored pattern:**
```python
from bedrock_agentcore.identity.auth import requires_access_token
from strands.tools.mcp import MCPClient
from mcp.client.streamable_http import streamablehttp_client

GATEWAY_URL = os.getenv("GEOCODING_GATEWAY_URL", "")
OAUTH2_ID_PROVIDER = os.getenv("OAUTH2_ID_PROVIDER", "")

@requires_access_token(
    provider_name=OAUTH2_ID_PROVIDER,
    scopes=["kyc-mcp/access"],
    auth_flow="M2M",
    into="oauth2_token",
)
def initialize_consolidation_agent(model, system_prompt, mcp_url, *, oauth2_token: str):
    mcp_client = MCPClient(
        lambda: streamablehttp_client(
            mcp_url, headers={"Authorization": f"Bearer {oauth2_token}"}
        )
    )
    with mcp_client:
        mcp_tools = mcp_client.list_tools_sync()
        agent = Agent(
            model=model,
            system_prompt=system_prompt,
            tools=[calculate_distance] + mcp_tools,
        )
    return mcp_client, agent
```

The `searchAddress` tool accepts `q` (address string), `format` ("json"), and `limit` parameters — the agent discovers these from the MCP tool schema automatically.

### Step 3 — Explain AgentCore Memory for compliance

For regulatory compliance, all agent conversations must be persisted as an audit trail. AgentCore Memory provides short-term session storage that captures the full conversation history (user messages, tool calls, agent responses).

The memory resource was already provisioned in Module 4 (terraform output: `memory_id`).

### Step 4 — Add memory to all agents

Add `AgentCoreMemorySessionManager` to each agent. The pattern is the same for all:

```python
import botocore.config
from bedrock_agentcore.memory.integrations.strands.config import AgentCoreMemoryConfig
from bedrock_agentcore.memory.integrations.strands.session_manager import AgentCoreMemorySessionManager

MEMORY_ID = os.getenv("MEMORY_ID", "")
REGION = os.environ.get("AWS_REGION", os.environ.get("AWS_DEFAULT_REGION", "us-east-1"))
BOTO_CONFIG = botocore.config.Config(retries={"max_attempts": 6, "mode": "adaptive"})

def _make_session_manager(actor_id: str) -> AgentCoreMemorySessionManager | None:
    if not MEMORY_ID:
        return None
    return AgentCoreMemorySessionManager(
        agentcore_memory_config=AgentCoreMemoryConfig(
            memory_id=MEMORY_ID,
            session_id=f"session-{uuid4()}",
            actor_id=actor_id,
        ),
        region_name=REGION,
        boto_client_config=BOTO_CONFIG,
    )

agent = Agent(
    model=model,
    system_prompt=SYSTEM_PROMPT,
    tools=[...],
    session_manager=_make_session_manager(f"agent-name-{uuid4()}"),
)
```

**Important:** The classes are in `bedrock_agentcore.memory.integrations.strands`, NOT in `strands.session`. The `strands.session` module only contains `FileSessionManager`, `S3SessionManager`, and `RepositorySessionManager` — it does not export the AgentCore memory integration. `AgentCoreMemorySessionManager` extends `strands.session.SessionManager` so it works as a native `session_manager` argument to `Agent`.

Apply this to:
- `agent_code/consolidation_agent/consolidation_agent.py`
- `agent_code/kyc_agent/kyc_agent.py`
- `agent_code/doc_extraction_agent/doc_extraction_agent.py`
- `agent_code/property_research_agent/property_research_agent.py`

Notes:
- `session_id` should be unique per invocation (use `uuid4()`)
- `actor_id` should identify the agent (e.g., `consolidation-agent-{uuid4()}`)
- The retry config handles the workshop quota limit (1 memory write per 4 seconds)
- Add `MEMORY_ID` as an environment variable in the terraform runtime module for each agent

### Step 5 — Redeploy

After refactoring, rebuild and redeploy the affected agents:

```bash
cd terraform
terraform taint module.docker_build_consolidation_agent.null_resource.trigger_build
terraform taint module.docker_build_kyc_agent.null_resource.trigger_build
terraform taint module.docker_build_doc_extraction_agent.null_resource.trigger_build
terraform taint module.docker_build_property_research_agent.null_resource.trigger_build
terraform apply
```

### Step 6 — Confirm

Ask the user:
- Does the consolidation agent still produce correct recommendations using the MCP geocoding tool?
- Are memory writes visible in the AgentCore console?
- Ready to proceed to Module 7 (Cleanup)?

### Validate

Run the module 1 test in remote mode to verify the refactored consolidation agent:

```bash
TEST_MODE=remote make test_module_1
```

**Important — update `tests/test_module_1.py` before running:**

The consolidation agent now uses `@requires_access_token` (added in this module), which requires a workload identity token. AgentCore only provides this token when `runtimeUserId` is present in the invocation. The test must be updated to pass it:

```python
# In tests/test_module_1.py, test_remote() — change:
result, _ = invoke_agent(client, arn, SAMPLE_INPUT)

# To:
result, _ = invoke_agent(client, arn, SAMPLE_INPUT, runtime_user_id="workshop-user")
```

Without this change the remote invocation will fail with:
```
ValueError: Workload access token has not been set. If invoking agent runtime via
SIGV4 inbound auth, please specify the X-Amzn-Bedrock-AgentCore-Runtime-User-Id header
```

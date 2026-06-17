# Module 6 Reference

## AgentCore Memory

### Terraform Resource

```hcl
resource "aws_bedrockagentcore_memory" "this" {
  name = "kyc_workshop_memory_<suffix>"
}
```

Output: `memory_id` — pass as `MEMORY_ID` environment variable to all agent runtimes.

### Python SDK Usage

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

### Key Points

- `memory_id`: From terraform output, shared across all agents
- `session_id`: Unique per invocation — enables conversation replay
- `actor_id`: Identifies the agent + user combination
- Retry config: Workshop accounts have a 1 write/4s quota — adaptive mode handles throttling
- Short-term only: No memory strategies needed for session persistence

## MCP Refactoring (Consolidation Agent)

### Before (Strands @tool)

```python
@tool
def geocode_address(address: str) -> dict:
    """Geocode an address using Nominatim API."""
    resp = requests.get(
        "https://nominatim.openstreetmap.org/search",
        params={"q": address, "format": "json", "limit": 1},
        headers={"User-Agent": "KYC-Workshop/1.0"},
    )
    ...
```

### After (MCP via Gateway)

```python
from bedrock_agentcore.identity.auth import requires_access_token
from strands.tools.mcp import MCPClient
from mcp.client.streamable_http import streamablehttp_client

GATEWAY_URL = os.getenv("GEOCODING_GATEWAY_URL", "")

@requires_access_token(
    provider_name=os.getenv("OAUTH2_ID_PROVIDER", ""),
    scopes=["gateway/invoke"],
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

### Why Refactor?

| Aspect | @tool (before) | MCP (after) |
|--------|---------------|-------------|
| Framework coupling | Strands-only | Any MCP client |
| Reusability | Single agent | All agents |
| Auth management | Inline headers | Gateway handles it |
| Monitoring | Custom logging | Gateway metrics |
| Rate limiting | None | Gateway policies |

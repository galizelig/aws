# Module 3 Reference

## Document Extraction Agent

### Strands Multimodal Input

Images are passed to agents using `list[ContentBlock]`:

```python
from strands.types.content import ContentBlock
from strands.types.media import ImageContent, ImageSource

content: list[ContentBlock] = [
    {"text": "Classify this document."},
    {"image": ImageContent(format="png", source=ImageSource(bytes=image_bytes))},
]
result = agent(content, structured_output_model=ClassificationResult)
```

### Structured Output with Pydantic

Define Pydantic models for each document type, then pass as `structured_output_model`:

```python
result = agent(content, structured_output_model=W2Form)
data = result.structured_output.model_dump()
```

### PDF Processing Flow

1. Receive base64-encoded PDF in payload
2. `pdfplumber` renders each page to PNG bytes at 150 DPI
3. Classification agent identifies page type via structured output
4. Extraction agent extracts fields using the matching Pydantic model
5. Results returned as list of `{document_type, extracted_data}` dicts

## KYC Research Agent

### MCP Client Connection Pattern

```python
from mcp.client.streamable_http import streamablehttp_client
from strands.tools.mcp import MCPClient

mcp_client = MCPClient(
    lambda: streamablehttp_client(
        mcp_url, headers={"Authorization": f"Bearer {token}"}
    )
)

with mcp_client:
    tools = mcp_client.list_tools_sync()
    agent = Agent(model=model, system_prompt=prompt, tools=tools)
    response = agent(input_text)
```

### OAuth2 Authentication

The `@requires_access_token` decorator from `bedrock_agentcore.identity.auth`:
- Obtains an OAuth2 token via M2M (machine-to-machine) flow
- Uses the credential provider registered in AgentCore
- Injects the token into the decorated function as a parameter
- Scopes: `["kyc-mcp/access"]`

## Property Research Agent

### Async Task Pattern

The property research agent uses a long-running task pattern:
1. First call with `address` → starts background thread, returns `{task_id, status: "BUSY"}`
2. Subsequent calls with `task_id` → returns results when complete or `{status: "BUSY"}`

### Tools Used

- **`AgentCoreBrowser`** — Headless browser for navigating web pages
- **`AgentCoreCodeInterpreter`** — Python execution environment for calculations

### Target Website

Clark County NV Assessor: `https://maps.clarkcountynv.gov/assessor/AssessorParcelDetail/site.aspx`

The agent decomposes the address, fills the search form, clicks through to parcel details, and extracts property information.

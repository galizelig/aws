# Module 1 Reference

## Strands Agent

`strands.Agent` is a lightweight agent framework that wraps an LLM model. It handles:
- System prompt injection
- Multi-turn conversation
- Tool calling (if tools are provided)
- Structured output extraction

```python
from strands import Agent
from strands.models import BedrockModel

model = BedrockModel(model_id="global.anthropic.claude-sonnet-4-6", temperature=0.0)
agent = Agent(model=model, system_prompt="You are a helpful assistant.")
response = agent("Analyze this data...")
```

## BedrockAgentCoreApp

`BedrockAgentCoreApp` from `bedrock_agentcore.runtime` wraps your agent function as an HTTP server compatible with AWS Bedrock AgentCore. The `@APP.entrypoint` decorator registers the function as the handler for incoming invocations.

```python
from bedrock_agentcore.runtime import BedrockAgentCoreApp

APP = BedrockAgentCoreApp()

@APP.entrypoint
async def handler(payload: dict[str, str]):
    # Process payload, return dict
    return {"result": "..."}

if __name__ == "__main__":
    APP.run()
```

## Payload Fields

The consolidation agent expects three string fields in the payload:

- **`kyc_data`** — Free-text summary from the KYC research agent (credit reports, income verification, lien records)
- **`doc_data`** — Structured extraction results from the document extraction agent (W2 fields, paystub fields, ID fields)
- **`property_data`** — Property research results (address, assessed value, tax info, construction details)

## Dockerfile Pattern

All workshop agents use the same Dockerfile pattern:
1. Base image: `ghcr.io/astral-sh/uv:python3.12-bookworm-slim`
2. Install dependencies with `uv pip install`
3. Add OpenTelemetry instrumentation for AgentCore tracing
4. Run as non-root `bedrock_agentcore` user
5. Entrypoint: `opentelemetry-instrument python -m <module_name>`

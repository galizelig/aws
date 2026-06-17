# Terraform Scaffold

This scaffold provides the root terraform configuration. The `modules/` directory
must be copied from the existing project or created separately:

- `modules/cognito/` — Cognito User Pool + App Client
- `modules/oauth2_credential_provider/` — AgentCore OAuth2 provider
- `modules/docker_build_push/` — ECR + CodeBuild image pipeline
- `modules/agentcore_runtime/` — AgentCore runtime deployment

The setup.sh script copies this scaffold into the project's `terraform/` directory.
If `modules/` already exists there, it will be preserved.

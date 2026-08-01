# 01 — Overview

## What Terraform provisions

1. **SageMaker execution role** — assumed by the endpoint container.
2. **`aws_sagemaker_model`** — points at the JumpStart TGI container image + prepackaged Llama-3.2-1B-Instruct artifacts in S3. `HUGGING_FACE_HUB_TOKEN` is injected into the container so it can pull the model at first boot (already accepted the EULA on your HF account per assumption). `ACCEPT_EULA=true` covers the Meta license consent that JumpStart requires.
3. **`aws_sagemaker_endpoint_configuration`** — either the serverless variant (6144 MB, max concurrency 1) or the real-time variant (`ml.g5.xlarge`). Chosen at plan time by `var.use_serverless_inference`.
4. **`aws_sagemaker_endpoint`** — the actual endpoint. Endpoint creation takes ~10 minutes on serverless, ~15 on real-time.
5. **ECR repo** for the Python app image (`force_delete = true`, lifecycle keeps last 5 tagged).
6. **EC2 t3.micro** running Amazon Linux 2023 with:
   - Instance profile → `sagemaker:InvokeEndpoint` on the endpoint's ARN + `ssm:GetParametersByPath` on `/simple-llm-powered-app/*` + SSM + ECR read-only.
   - user-data installs Docker, the ECR credential helper, and a systemd unit that pulls `:latest` from ECR, fetches env vars from SSM, and runs the container on port 80.
7. **SSM parameters** — `SAGEMAKER_ENDPOINT_NAME`, `SAGEMAKER_MODEL_ID`, `AWS_REGION`, `APP_ENV`, `LOG_LEVEL`. Fetched on every container restart via `ExecStartPre`.
8. **Security group** — HTTP 80 in from `0.0.0.0/0`; no SSH.

## What the app does

- FastAPI mounts a Strawberry GraphQL router at `/graphql` with GraphiQL enabled.
- The `explainWord` mutation loads a Jinja prompt template (`prompts/v1.j2`), asks the PydanticAI `Agent` to run it, and returns the structured result.
- The `Agent` is built once at module import with a `SagemakerModel` (our custom PydanticAI `Model` subclass) that delegates the actual call to `SagemakerProvider`.
- `SagemakerProvider` builds the TGI-flavoured JSON payload (`{"inputs": …, "parameters": {…}}`) and calls `sagemaker-runtime:InvokeEndpoint` with `boto3`. `boto3` picks up credentials from the EC2 instance profile via IMDS — no static keys.

## Why this shape

- **Provider abstraction** mirrors `qwen-tts-playground` — a `base.py` + `registry.py` + one concrete provider. Adding Anthropic or a local Ollama endpoint later is one new file.
- **PydanticAI custom `Model`** means the `Agent` still runs Pydantic-validated outputs (`NativeOutput(WordExplanation)`) — you get all the schema-enforcing goodness without needing OpenAI SDK compatibility.
- **No OpenAI SDK** for SageMaker: SigV4 signing is a `boto3` job, not a `bearer token` job.

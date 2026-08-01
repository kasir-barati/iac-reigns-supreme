# 03 — How PydanticAI talks to SageMaker

## The abstraction

```
┌─────────────────────────────────────────────────────────────────────┐
│ Strawberry resolver:  explain_word(word, context)                   │
└────────────────────────────────────┬────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────┐
│ modules/explain_word/agent.py                                       │
│   _AGENT = pydantic_ai.Agent(SagemakerModel(...), NativeOutput(...))│
└────────────────────────────────────┬────────────────────────────────┘
                                     │  Agent.run(prompt)
                                     ▼
┌─────────────────────────────────────────────────────────────────────┐
│ modules/explain_word/pydantic_ai_model.py                           │
│   SagemakerModel.request(messages, settings, params)                │
│     - flatten messages to a plain-text prompt                       │
│     - delegate to llm_provider.complete(LlmRequest)                 │
└────────────────────────────────────┬────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────┐
│ modules/explain_word/providers/sagemaker.py                         │
│   SagemakerProvider.complete(LlmRequest)                            │
│     - build TGI payload {"inputs":..., "parameters":{...}}          │
│     - boto3.client("sagemaker-runtime").invoke_endpoint(...)        │
│     - parse [{"generated_text": "..."}]                             │
└─────────────────────────────────────────────────────────────────────┘
```

## Why not the OpenAI SDK

- The OpenAI SDK expects a bearer-token protocol (`Authorization: Bearer …`).
- SageMaker endpoints require **SigV4** — every request has to be signed with your AWS credentials.
- `boto3` handles SigV4 automatically. `openai.AsyncOpenAI(base_url=…)` does not.

You can't just point OpenAI SDK at a SageMaker endpoint. That's why we built a boto3-based provider.

## Why an abstraction at all

The `smart-novel-beatrice` reference uses an OpenAI-compatible provider under the same abstraction. If you ever swap SageMaker for a self-hosted vLLM or OpenAI proper, the provider file changes; the resolver, agent, model, and GraphQL schema do not.

## PydanticAI's `Model` interface

We inherit `pydantic_ai.models.Model` and implement:

- `model_name: str` — reported in logs and traces.
- `system: str` — used by PydanticAI internals; we return `"sagemaker"`.
- `request(messages, model_settings, model_request_parameters) -> ModelResponse` — the actual work.

We flatten the message history into a Llama-style prompt with `### User` / `### Assistant` sections, run the completion, and wrap the response in a `ModelResponse(parts=[TextPart(content=...)])`. `RequestUsage()` is empty because `InvokeEndpoint` does not return token counts.

## Local development

The provider still needs AWS credentials to invoke SageMaker. For local dev:

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login
cd app
make init
SAGEMAKER_ENDPOINT_NAME="$(aws ssm get-parameter \
  --name /simple-llm-powered-app/SAGEMAKER_ENDPOINT_NAME \
  --query 'Parameter.Value' --output text)" make dev
```

Or use `docker compose up` with a bind-mount on `~/.aws` — see the commented-out block in `compose.yml`.

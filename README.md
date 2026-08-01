# simple-llm-powered-app

Puts a small LLM behind an app you can call:

- **AWS SageMaker Serverless Inference** hosting **Llama-3.2-1B-Instruct** via SageMaker JumpStart.
- **Python + PydanticAI** wrapping the SageMaker endpoint through our own provider abstraction (mirrors `qwen-tts-playground/src/modules/synthesize/providers`).
- **Strawberry GraphQL** with two operations:
  - `query { healthcheck { status } }` — hardcoded `"running"`.
  - `mutation { explainWord(word, context) { … } }` — the actual LLM call.

## Layout

```
app/
├── pyproject.toml .releaserc.json Dockerfile compose.yml Makefile .env.example
└── src/
    ├── main.py                                 # FastAPI + Strawberry mount
    ├── schema.py                               # Query + Mutation
    ├── utils/{__init__.py, config.py}          # pydantic-settings
    └── modules/
        ├── healthcheck/resolver.py
        └── explain_word/
            ├── agent.py                        # PydanticAI Agent
            ├── pydantic_ai_model.py            # SagemakerModel adapter
            ├── resolver.py types.py
            ├── prompts/v1.j2
            └── providers/
                ├── base.py                     # LlmProvider ABC
                ├── registry.py                 # factory
                └── sagemaker.py                # boto3 sagemaker-runtime

terraform/
├── versions.tf backend.tf variables.tf data.tf
├── ecr.tf iam_ec2.tf security_group.tf
├── sagemaker.tf                                # model + endpoint config + endpoint
├── ssm_parameters.tf                           # endpoint name -> SSM
├── ec2.tf                                      # AL2023 + docker + SSM env-file
└── outputs.tf

.github/
├── docs/
└── workflows/
    ├── terraform.yml                           # manual apply / destroy
    └── release.yml                             # semantic-release + SSM redeploy
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [03 — How PydanticAI talks to SageMaker](.github/docs/03-provider-abstraction.md)
- [04 — Cost & serverless fallback](.github/docs/04-cost.md)
- [Resources](.github/docs/resources.md)

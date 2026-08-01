# 02 — Usage

## Prerequisites

- Bootstrap on `main` applied.
- `AWS_ROLE_ARN` and `HF_TOKEN` set as GitHub Actions secrets.
- You have accepted the **Meta Llama 3.2 license** on your HuggingFace account and have read access to `meta-llama/Llama-3.2-1B-Instruct`.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.
- Terraform ≥ 1.10, Node 20, Python 3.12, `uv`.

## Provision — via GitHub Actions (recommended)

1. In the repo, go to **Actions → terraform-apply → Run workflow**.
2. Pick `apply`. Wait ~10-15 minutes (SageMaker endpoint takes a while).
3. Once the workflow is green, note the outputs from the run — you'll see `sagemaker_endpoint_name`, `graphql_url`, etc.

## Provision — locally

Requires `HF_TOKEN` in your shell:

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login --profile iac-reigns-supreme
export TF_VAR_hf_token="hf_xxx…"

cd terraform
terraform init
terraform apply
```

## Release the app

Push a Conventional Commit to the branch:

```bash
git commit -m "feat: initial release"
git push origin simple-llm-powered-app
```

The `release` workflow will:

- Run semantic-release, bumping `app/pyproject.toml`.
- Build + push the Docker image (`:VERSION` and `:latest`) to ECR.
- SSM the EC2 to restart the systemd unit, which pulls `:latest`.

## Try it out

```bash
cd terraform
terraform output graphql_url        # http://<ip>/graphql
```

Open GraphiQL in a browser and run:

```graphql
query {
  healthcheck { status }
}

mutation {
  explainWord(
    word: "impulse",
    context: "She acted on impulse and booked a flight home the same night."
  ) {
    meaning
    simplifiedExplanation
    synonyms
    antonyms
  }
}
```

The first mutation call will be slow (~30 s cold start on serverless — that's the JumpStart image warming up). Follow-up calls should be a few seconds.

## Destroy

Either:

- **GitHub Actions**: run `terraform-apply` with `destroy`.
- **Locally**:
  ```bash
  export TF_VAR_hf_token="hf_xxx…"   # can be empty for destroy
  ./scripts/destroy.sh
  ```

**Destroy the SageMaker endpoint whenever you're not testing** — see [04 — Cost](04-cost.md).

# 04 — Cost & the serverless fallback

## Why this branch is the most expensive one

Every other branch in this repo runs on the free tier. This one uses SageMaker, which is not free-tier eligible in any variant.

## Serverless Inference (default)

- `serverless_config = { memory_size_in_mb = 6144, max_concurrency = 1 }`.
- Pay only for actual inference time — memory-seconds. Idle cost is zero.
- Cold start: ~30 s. Every request after that goes to a warm container until it scales down (~5 min after last request).
- At the demo scale ("a couple of requests then destroy"): probably a **few cents in total**.

Pricing model: `€ ≈ (memory_gb) × (duration_seconds) × 0.00016` per invocation (eu-central-1 approximate).

## Real-time fallback

If SageMaker refuses to deploy the JumpStart image as serverless — some images require GPU which serverless does not support — flip:

```hcl
variable "use_serverless_inference" { default = false }
```

Terraform will instead create the endpoint on `ml.g5.xlarge`:

- ~**€1.30/hour** ≈ ~€30/day. **This runs whether or not you send requests.**
- Cold start is instant after the first ~15-minute deployment.

**If you fall back to real-time, `terraform destroy` the moment you're done.** The included `scripts/destroy.sh` does exactly that.

## How to tell what mode you're on

```bash
cd terraform
terraform output sagemaker_endpoint_type   # "serverless" or "realtime"
```

## What to do if the endpoint fails to deploy

- Check the AWS console: **SageMaker → Endpoints → simple-llm-powered-app-llama → Endpoint status**.
- If status is `Failed`, click through to see the CloudWatch logs. Common reasons:
  - `HUGGING_FACE_HUB_TOKEN` missing or invalid → re-check the `HF_TOKEN` GitHub secret.
  - EULA not accepted → the container refused to run. Terraform sets `ACCEPT_EULA=true`; if the model still refuses, accept the Llama license on the HF page while signed in with the account matching your token.
  - Image doesn't support serverless → the log usually says "Serverless inference not supported for this container". Switch to real-time.

## Kill switch

```bash
# From the branch's working tree:
./scripts/destroy.sh
```

That removes the SageMaker endpoint, endpoint config, model, EC2, EIP-less network, ECR repo, IAM roles, and all SSM parameters. The bootstrap S3 bucket and IAM role stay intact.

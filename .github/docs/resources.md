# Resources managed on `simple-llm-powered-app`

Costs assume `eu-central-1`, EUR per hour, `730 h / month`.

## Free-tier friendly

| Resource name                                     | Resource type       | Estimated hourly cost (EUR) |
| ------------------------------------------------- | ------------------- | --------------------------- |
| `simple-llm-powered-app-app`                      | EC2 t3.micro        | ≈ €0.011                    |
| Root EBS volume (8 GB gp3)                        | EBS gp3             | ≈ €0.001                    |
| `simple-llm-powered-app`                          | ECR repository      | ≈ €0.0001                   |
| ECR lifecycle policy                              | ECR config          | Free                        |
| `simple-llm-powered-app-web`                      | Security group      | Free                        |
| `simple-llm-powered-app-ec2`                      | IAM role + profile  | Free                        |
| `simple-llm-powered-app-sagemaker-exec`           | IAM role            | Free                        |
| `/simple-llm-powered-app/*` (5 SSM parameters)    | SSM Parameter Store | Free (Standard tier)        |

## SageMaker (the expensive bit)

### Path A — Serverless Inference (default)

| Resource name                                     | Resource type                     | Estimated hourly cost (EUR) |
| ------------------------------------------------- | --------------------------------- | --------------------------- |
| `simple-llm-powered-app-llama` (serverless)       | SageMaker Serverless Endpoint     | **€0 idle**; ~€0.001 per invocation at 6 GB / few seconds |

### Path B — Real-time fallback (`use_serverless_inference = false`)

| Resource name                                     | Resource type                     | Estimated hourly cost (EUR) |
| ------------------------------------------------- | --------------------------------- | --------------------------- |
| `simple-llm-powered-app-llama` (`ml.g5.xlarge`)   | SageMaker real-time endpoint      | **≈ €1.30 / hour**          |

**Why real-time is worth flagging:** it's on 24/7 whether or not you make requests. €1.30 × 24 × 30 ≈ €940/month if left running. **Destroy it as soon as you're done experimenting.**

## Total (approximate)

- Serverless mode, idle: ≈ **€0.013 / hour** (EC2 + EBS + ECR).
- Serverless mode, ~10 requests/day: still << €0.10 / day.
- Real-time mode: ≈ **€1.32 / hour** while the endpoint exists.

## Destroy

```bash
./scripts/destroy.sh
```

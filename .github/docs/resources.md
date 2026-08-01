# Resources managed on `dockerized-rest-api-in-python`

| Resource name                                   | Resource type       | Estimated hourly cost (EUR) |
| ----------------------------------------------- | ------------------- | --------------------------- |
| `dockerized-rest-api-in-python-app`             | EC2 t3.micro        | ≈ €0.011                    |
| Root EBS volume (8 GB gp3)                      | EBS gp3             | ≈ €0.001                    |
| `dockerized-rest-api-in-python`                 | ECR repository      | ≈ €0.0001                   |
| ECR lifecycle policy                            | ECR config          | Free                        |
| `dockerized-rest-api-in-python-web`             | Security group      | Free                        |
| `dockerized-rest-api-in-python-ec2`             | IAM role + profile  | Free                        |
| `/dockerized-rest-api-in-python/*` (2 params)   | SSM Parameter Store | Free (Standard tier)        |

Approx **€0.012/hour** while running.

## Destroy

```bash
./scripts/destroy.sh
```

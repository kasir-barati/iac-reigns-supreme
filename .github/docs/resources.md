# Resources managed on `dockerized-reactjs`

| Resource name                | Resource type      | Estimated hourly cost (EUR) |
| ---------------------------- | ------------------ | --------------------------- |
| `dockerized-reactjs-app`     | EC2 t3.micro       | ≈ €0.011                    |
| Root EBS volume (8 GB gp3)   | EBS gp3            | ≈ €0.001                    |
| `dockerized-reactjs`         | ECR repository     | ≈ €0.0001 (< 1 GB stored)   |
| ECR lifecycle policy         | ECR config         | Free                        |
| `dockerized-reactjs-web`     | Security group     | Free                        |
| `dockerized-reactjs-ec2`     | IAM role + profile | Free                        |
| Data transfer out            | AWS bandwidth      | Free (100 GB free tier)     |

Approx **€0.012/hour** while the instance is running. Free-tier covers 750 h/month of `t3.micro` and 500 MB of ECR storage on new accounts.

## Destroy

```bash
./scripts/destroy.sh
```

The ECR repo is declared with `force_delete = true`, so images do not have to be removed by hand.

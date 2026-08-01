# Resources managed on `dockerized-nestjs`

| Resource name                | Resource type      | Estimated hourly cost (EUR) |
| ---------------------------- | ------------------ | --------------------------- |
| `dockerized-nestjs-app`      | EC2 t3.micro       | ≈ €0.011                    |
| Root EBS volume (8 GB gp3)   | EBS gp3            | ≈ €0.001                    |
| `dockerized-nestjs`          | ECR repository     | ≈ €0.0001                   |
| ECR lifecycle policy         | ECR config         | Free                        |
| `dockerized-nestjs-web`      | Security group     | Free                        |
| `dockerized-nestjs-ec2`      | IAM role + profile | Free                        |

Approx **€0.012/hour** while running.

## Destroy

```bash
./scripts/destroy.sh
```

# Resources managed on `hello-world`

| Resource name         | Resource type        | Estimated hourly cost (EUR) |
| --------------------- | -------------------- | --------------------------- |
| `hello-world-app`     | EC2 t3.micro         | ≈ €0.011                    |
| Root EBS volume (8 GB gp3) | EBS gp3         | ≈ €0.001                    |
| `hello-world-web`     | Security group       | Free                        |
| `hello-world-ec2`     | IAM role + profile   | Free                        |
| Data transfer out (first 100 GB/month)  | EC2 network | Free (100 GB free tier) |

Approx **€0.012/hour** — a couple of cents per day. Free-tier eligible on new accounts (750 hours/month of `t3.micro`).

## Destroy

```bash
./scripts/destroy.sh
```

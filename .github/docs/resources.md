# Resources managed on `dockerized-nestjs-reactjs`

| Resource name                                    | Resource type      | Estimated hourly cost (EUR) |
| ------------------------------------------------ | ------------------ | --------------------------- |
| `dockerized-nestjs-reactjs-backend-app`          | EC2 t3.micro       | ≈ €0.011                    |
| `dockerized-nestjs-reactjs-frontend-app`         | EC2 t3.micro       | ≈ €0.011                    |
| Root EBS volumes (2 × 8 GB gp3)                  | EBS gp3            | ≈ €0.002                    |
| `dockerized-nestjs-reactjs-backend`              | ECR repository     | ≈ €0.0001                   |
| `dockerized-nestjs-reactjs-frontend`             | ECR repository     | ≈ €0.0001                   |
| `dockerized-nestjs-reactjs-backend-eip`          | Elastic IP         | Free while attached, ≈ €0.005/h if released |
| `dockerized-nestjs-reactjs-web`                  | Security group     | Free                        |
| `dockerized-nestjs-reactjs-ec2`                  | IAM role + profile | Free                        |

Approx **€0.024/hour** while both instances run — roughly the price of two `t3.micro`s.

**Elastic IP gotcha:** an EIP is free while attached to a running instance, but AWS charges for it when it's *not* attached (e.g. when you stop the instance without terminating it). Terraform-destroy releases the EIP; stopping the instance without destroying it does not.

## Destroy

```bash
./scripts/destroy.sh
```

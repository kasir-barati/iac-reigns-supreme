# Resources managed on `main` (bootstrap stack)

| Resource name                                                 | Resource type        | Estimated hourly cost (EUR) |
| ------------------------------------------------------------- | -------------------- | --------------------------- |
| `iac0reigns0supreme-terraform-state-bucket-kasir-barati`      | S3 bucket            | ≈ €0.00003                  |
| `github-actions-iac-reigns-supreme`                           | IAM role             | Free                        |
| GitHub OIDC provider                                          | IAM OIDC provider    | Free                        |

Total: effectively €0. Free-tier covers the first 5 GB of S3 storage.

## Destroy

Only run this after every feature branch stack has been destroyed:

```bash
./scripts/destroy.sh
```

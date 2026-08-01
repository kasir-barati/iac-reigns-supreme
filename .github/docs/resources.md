# Resources managed on `reactjs`

| Resource name                                | Resource type      | Estimated hourly cost (EUR) |
| -------------------------------------------- | ------------------ | --------------------------- |
| `iac-reigns-supreme-reactjs-kasir-barati`    | S3 bucket          | ≈ €0.000005 (a few kB stored) |
| S3 static website hosting configuration      | S3 config          | Free                        |
| Bucket policy + public-access-block          | S3 config          | Free                        |
| GET requests                                 | S3 request pricing | ≈ €0.00000004 / request      |
| Data transfer out (first 100 GB/month)        | AWS bandwidth      | Free tier                   |

Practically zero. First 5 GB of S3 storage and 100 GB egress are Free-Tier for 12 months on new accounts.

## Destroy

```bash
./scripts/destroy.sh
```

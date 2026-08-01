# hello-world

Provisions the simplest thing that works: one EC2 running Nginx, serving a hello-world page on port 80 to the public internet.

## What's on this branch

```
terraform/                 # single Terraform root
├── versions.tf            # Terraform + provider pins
├── backend.tf             # S3 backend (state key = hello-world/terraform.tfstate)
├── variables.tf           # region, instance_type, name_prefix
├── data.tf                # default VPC/subnets + latest AL2023 AMI
├── security_group.tf      # inbound HTTP only; no SSH
├── iam_ec2.tf             # instance profile with AmazonSSMManagedInstanceCore
├── ec2.tf                 # the instance + Nginx user-data
└── outputs.tf             # instance_id, public_ip, url
scripts/destroy.sh
.github/docs/
├── 01-overview.md
├── 02-usage.md
└── resources.md
```

Read on:

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [Resources](.github/docs/resources.md)

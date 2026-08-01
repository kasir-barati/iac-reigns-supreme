# 01 — Overview

## What this branch does

Provisions a single Amazon Linux 2023 EC2 instance in `eu-central-1`. The instance's user-data:

1. Installs Nginx from the AL2023 repo.
2. Writes a static `index.html` saying "Hello, world!".
3. Enables + starts the `nginx` service.

Anyone on the internet can `GET http://<public-ip>/` and see the page.

## Architecture

```
    Internet
       │
       ▼
┌────────────────────────────────────────────┐
│   Security group: hello-world-web          │
│      ingress: TCP 80 from 0.0.0.0/0        │
│      (no SSH, no anything else)            │
└────────────────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────────┐
│   EC2 t3.micro (Amazon Linux 2023)         │
│      user-data installs Nginx              │
│      IAM: AmazonSSMManagedInstanceCore     │
│      IMDSv2 required                       │
└────────────────────────────────────────────┘
```

## Design choices

- **Default VPC & subnets.** The default VPC AWS creates for every account has public subnets and an internet gateway wired up. We use `data "aws_vpc" "default"` + `data "aws_subnets" "default"` to grab it. Building a VPC just to serve a hello page is overkill.
- **No SSH.** Port 22 is closed. If you need a shell on the box use `aws ssm start-session --target <instance-id>`. The instance profile carries `AmazonSSMManagedInstanceCore` for that.
- **AL2023 not Ubuntu.** AL2023 already has SSM Agent, IMDSv2 support, and Nginx in the default repos. One less thing to install by hand.
- **IMDSv2 required.** `http_tokens = "required"` on the metadata options forces token-based access; the older IMDSv1 is disabled.
- **No Elastic IP.** The public IP is auto-assigned. If the instance is stopped and started, or Terraform recreates it, you get a new IP. For a demo that's fine — read the new IP off `terraform output url`.
- **`t3.micro`.** Free-tier eligible for the first 750 hours/month on new AWS accounts.

# 02 — Usage

## Prerequisites

- The bootstrap stack on `main` has been applied — see the bootstrap docs on `main`.
- Your local AWS profile (`iac-reigns-supreme`) is logged in via SSO.
- Terraform ≥ 1.10 is on your `PATH`.

## Deploy

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login --profile iac-reigns-supreme

cd terraform
terraform init
terraform apply
```

`terraform init` downloads the AWS provider and configures the S3 backend. `terraform apply` prints a plan; type `yes`.

When it finishes:

```bash
terraform output url
# → "http://18.185.xxx.xxx"
```

Open the URL in a browser — it can take 30–60 seconds after `apply` finishes for Nginx to be running (user-data is asynchronous).

## Log into the instance without SSH

```bash
INSTANCE_ID="$(terraform output -raw instance_id)"
aws ssm start-session --target "${INSTANCE_ID}"
```

You'll get a shell as `ssm-user`. `sudo -i` for root.

Check that user-data succeeded:

```bash
sudo cat /var/log/cloud-init-output.log
sudo systemctl status nginx
```

## Change the HTML

The page is served straight from `/usr/share/nginx/html/index.html`. Two options:

- Change `local.user_data` in `terraform/ec2.tf` — but that causes Terraform to recreate the instance (user-data is only run at first boot).
- SSM in and edit the file:
  ```bash
  aws ssm start-session --target "${INSTANCE_ID}"
  sudo vi /usr/share/nginx/html/index.html
  ```

## Destroy

```bash
./scripts/destroy.sh
```

That runs `terraform destroy -auto-approve` on this Terraform root only. The bootstrap S3 bucket is untouched.

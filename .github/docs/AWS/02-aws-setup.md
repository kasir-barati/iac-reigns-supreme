# AWS Account Setup

You need one AWS account, an admin user in [AWS IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html) ([SSO](https://docs.aws.amazon.com/res/latest/ug/sso-idc.html)), and the AWS CLI configured locally. That's it — no root access keys, no console button-clicking beyond the initial IAM Identity Center enablement.

## Why not the Root User?

The root user is the account owner. It has irrevocable full access and cannot be scoped, [MFA](https://aws.amazon.com/iam/features/mfa/)'d away, or audited well. AWS recommends using it only to:

- Create the AWS account.
- Enable IAM Identity Center.
- Create the first admin user in IAM Identity Center.
- Recover the account if you lose everything else.

For every day work — including running Terraform — use a scoped user managed through IAM Identity Center.

## One-time Setup

Done in the console with the root user:

1. Sign in to https://console.aws.amazon.com/ as root and set the region selector (top right) to `Europe (Frankfurt) — eu-central-1`.
2. Enable **IAM Identity Center** (search "IAM Identity Center" in the console).
   - Choose "Enable" and accept the default identity source ("Identity Center directory").
3. Create a **Permission set**:
   - Name: `AdministratorAccess`
   - Session duration: 4 hours
   - Attach the AWS-managed policy `AdministratorAccess`.
4. Create a **User**:
   - Username: your name (e.g. `myIacAdmin`)
   - Email: your inbox — you'll get an invitation to set a password + enrol MFA.
5. Assign the user to the account with the `AdministratorAccess` permission set.
6. Note the **AWS access portal URL** shown on the IAM Identity Center dashboard (looks like `https://d-xxxxxxx.awsapps.com/start`). You'll need it below.
7. Sign out of the root user and never use it again for day-to-day work.

## Local machine setup

[Install the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) & configure an SSO profile:

```bash
aws configure sso
```

Answer the prompts:

- SSO start URL: the portal URL from step 6 above.
- SSO region: `eu-central-1`.
- Default region: `eu-central-1`.
- Default output format: `json`.
- CLI profile name: `iac-reigns-supreme`.

Log in whenever your session expires:

```bash
aws sso login --profile iac-reigns-supreme
export AWS_PROFILE=iac-reigns-supreme
aws sts get-caller-identity   # sanity check
```

> [!TIP]
>
> `sts` stands for [Security Token Service](https://docs.aws.amazon.com/whitepapers/latest/navigating-gdpr-compliance/temporary-access-tokens-through-aws-sts.html). Long story short, it is a foundational web service that enables you to request temporary, limited-privilege credentials for users and applications instead of relying on long-term access keys which expire after some time.

## GitHub setup

After you run the bootstrap (see [Bootstrap](./03-bootstrap.md)), put two secrets into the repo (`Settings → Secrets and variables → Actions`):

| Secret         | Value                                                                                                                   |
| -------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `AWS_ROLE_ARN` | The `github_actions_role_arn` output from the bootstrap                                                                 |
| `HF_TOKEN`     | Only needed for the `simple-llm-powered-app` branch which you can create [here](https://huggingface.co/settings/tokens) |

## Cost note

Everything in this doc is free:

- IAM Identity Center: free.
- IAM users, roles, policies: free.
- AWS CLI: free.

The first thing that costs money is the bootstrap S3 bucket, which is a couple of cents per month.

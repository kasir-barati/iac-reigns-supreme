So I just wanna ask LLM to do the following, but I am unsure of potential questions it might come up with. So I though to ask you first to refine and address any source of potential confusion and potential questions:​‌

Some notes:

- Use `eu-central-1` region.
- Write in chunks to not over load the write tool.
- Write documents in markdown format.
- Feature branches:
  - No feature branch should depend on another feature branch.
  - Feature branches are completely independent.
  - Each feature branch starts from: c4822d61065c69dbb3bf5e0dfe5177d4d66dfb20
- No need to validate, just verify the code you write for NodeJS/Python is executeable and buildable. I will test them myself later and when I say I test them I mean I run them against real AWS to see if they would work. But you do NOT have to worry about that, just make sure the terraform files you are writing are valid and the resources you use exists.
  - Run `terraform fmt + terraform validate` only. Do NOT run `terraform plan` (no AWS creds available).
- Make sure to look at `https://github.com/kasir-barati/piper-tts-rest-api/tree/b58fc8b98dfe54750790ca654b0deb73bfdb2df7` for concrete details on how to keep the `package.json` version in sync with docker image tag: `https://github.com/kasir-barati/piper-tts-rest-api/tree/b58fc8b98dfe54750790ca654b0deb73bfdb2df7/.releaserc.json`. And as for Python look at `https://github.com/kasir-barati/smart-novel-beatrice/tree/1b420bdf74e32b702b6b4dd4a2f959186f4323c3`.
  Version source of truth:
  - package.json version
  - pyproject.toml version
  Semantic Release must (again do NOT care about the fact that I will never merge anything back to main branch since this is just a demo repo):
  1. Calculate next version.
  2. Update version file.
  3. Create git tag.
  4. Build docker image.
  5. Push image tagged with version.
- I do NOT intend to create secrets or env vars manually.
  - Avoid static secrets.
  - Applications running on EC2 should receive AWS permissions through Instance Profiles.
  - Do NOT generate AWS access keys.
- Terraform outputs may expose URLs, ARNs and resource identifiers only.
- Wherever I have talked about deploying the app using EC2 I meant to say:
  - Use plain EC2.
    - Terraform outputs `instance_id`; workflow reads it via aws ec2 describe-instances --filters "tag:Name=...". Then GitHub Action knows which EC2 instance it should SSM into.
  - No ECS.
  - No EKS.
  - GitHub Actions uses aws ssm send-command to pull and restart the container. No port 22 open.
  - Instances should run the Docker image then. 
  - Pipeline:
    - Terraform creates ECR + EC2 + IAM once.
    - CI on each release: builds versioned image → pushes :VERSION and :latest to ECR → SSM command tells EC2 to docker pull :latest && docker restart.
    - Terraform does not need to re-run per release.
- Everything must live in a single repository. Each feature branch builds on main.
  - AKA branches never merge into main.
- Each branch contains only one terraform root. So imagine that the bootstrap step is living in a separate repo (although in this example we are going to have a single Terraform root).
  - Each branch replaces the terraform root entirely.
  - Each feature branch starts from c4822d61065c69dbb3bf5e0dfe5177d4d66dfb20 so they will only have their own Terraform root.
- Whenever you wanna create EC2 or SageMaker use the cheapest instance types that can reasonably run the workload and also this is a dummy project, so I will just run a couple of requests and then kill them all.
  - SageMaker:
    - Use Serverless Inference if compatible (cheapest, pay-per-request), OR
    - Use ml.g5.xlarge real-time endpoint with a big cost warning + scripts/destroy.sh prominently documented, OR
    - Deploy Llama-3.2-1B on the same EC2 (skip SageMaker entirely — but you specifically want SageMaker).
- Whenever I say it should accessible though its IP mean security groups should allow HTTP requests but NOT SSH.
- GitHub Actions should deploy only on push to the main branch.
  - The should release and push a new image to AWS ECR whenever a new release has been detected by `@semantic-release`.
  - Since this is just a demo do NOT care about what will happen to feature branches. I will test them separately.
- Do not use Route53, do not use custom domains. Use public EC2 IPs and AWS-generated endpoints only whenever needed.
- For every feature branch create `.github/docs/resources.md` containing (get approximate Euro/hour):
  - resource name
  - resource type
  - estimated hourly cost

- Generate `scripts/destroy.sh` which destroys only resources managed by that branch's Terraform root module.
  - Empty S3 buckets before destroy (versioned buckets need aws s3 rm --recursive + delete markers).
  - Force-delete ECR repos with force_delete = true in the Terraform ECR resource (so destroy works even with images).
  - Run terraform destroy -auto-approve."
- Cost optimization is extremely important. Use AWS Free Tier eligible services whenever possible. Prefer:
  - t3.micro
  - S3
  - ECR
  - IAM

  Avoid expensive services unless explicitly required. When a service may incur significant cost, document:

  - why it is needed
  - estimated monthly cost
  - how to destroy it
- EIP is only required for `dockerized-nestjs-reactjs` backend (because the frontend build hardcodes it). Other branches use the auto-assigned public IP; document that this changes if the instance is stopped or replaced.
- Terraform configures an ECR lifecycle policy keeping only the 5 most recent tagged images.

I know basics of AWS and Terraform but nonetheless I want you to document it inside `.github/docs` and start explaining how each part works, e.g. also talk about root account and if I need to e.g. create any access token or new user with certain permissions since I believe we do NOT wanna use root account.

## Bootstrap

I would like to be able to configure and setup AWS services using Terraform in GitHub Actions, but first I need to have a bootstrap Terraform project. In the `main` branch I just want to have a bootstrap stack where we have a small separate Terraform project which creates:

- S3 bucket:
  - Call it "iac-reigns-supreme-terraform-state-bucket-kasir-barati".
  - Imagine I am exercising trunk-based development. So merging into main means it should be released to production. AKA no staging or any other environment is needed.
  - Since I am using Terraform >= 1.10, state locking can use S3 native lock files.
- IAM role:
  - This role needs to be assumed in the GitHub Actions.
  - Do NOT create long-lived AWS access keys.
    - Local bootstrap run: user authenticates via AWS IAM Identity Center (SSO) with aws sso login. Document this in `.github/docs/02-aws-setup.md`, including creating an admin permission set.
  - Use GitHub OIDC of kasir-barati/iac-reigns-supreme
  - Scope it down to only services which will be used in the following feature branches (so it should cover all of them even though some of the might not use some of the services).

Bootstrap stack uses local state.

Everything else uses:

- S3 backend.
- S3 native locking.

I do NOT care about all branches sharing one S3 backend bucket since they will never be merged back to main!

## Hello World

Then create a new branch and call it `hello-world`. There I wanna just provision a simple AWS EC2 with an Nginx inside it where we just show a simple hello world message when you open index tab. Do NOT hesitate to talk about how to use it too; when I say use I mean like how to say terraform init or terraform apply, stuff like that. And document as much as you like in `.github/docs`.

## ReactJS -- Static Website Hosting

Then create a new branch called `reactjs` and show how can we setup and then deploy a ReactJS app to an AWS S3 bucket and then make it public. So we can host it on AWS S3 without a custom domain by using S3 Static Website Hosting. Document it inside `.github/docs` and start explaining how each part works.

Also add another page so when I am in the landing page I can go to that page. This way I can make sure navigation works just fine.

## Dockerized ReactJS -- GitHub Actions + Auto Versioning

Create a branch called `dockerized-reactjs`. Then build the image in a GitHub Action, push it into AWS ECR with the tag which should come from the `package.json` files, but we must use `@semantic-release` and bump the version in the `package.json`. This way the version of a release stays in sync with what we have inside the `pacakge.json`. Use Vite SSR with a small Express server as the entry point (server.js). Use React Router 7 (or v6) in library mode with StaticRouter on the server and BrowserRouter on the client. Dockerfile CMD runs node server.js. No Nginx needed — Express serves both static assets and SSR responses. The fetch to https://dummy.restapiexample.com/api/v1/employee/1 happens on the server during SSR. The rendered HTML already contains the employee data before hydration. The returned value would be something like `{"status":"success","data":{"id":1,"employee_name":"Tiger Nixon","employee_salary":320800,"employee_age":61,"profile_image":""},"message":"Successfully! Record has been fetched."}`. Finally we have to just present this in the UI.

Then I just want to be able to open my simple app in the browser where the landing page (`/`) would have a link to a single dummy employee and there I can see employee info. This way I can test that its navigation is working just fine.

## Dockerized NestJS

Create a new branch called `dockerized-nestjs` where we deploy a simple dummy GraphQL API written in NestJS (code first approach). The GraphQL API playground must be reachable for me to test this. Just have a single query `healthcheck: Healthcheck` returning `{ version: String!, ready: Boolean! }` (read version from `package.json` and make sure `package.json` is preset in the final image) and if the app is ready (for now as long as the app runs just return true). And a single mutation to create a user (store it in memory, user has fields `{ id: ID!, name: String!, email: String! }`. Server generates `id (UUID)`. Mutation `input: { name, email }`) with a single user query which accepts the user ID and return the in-memory value or throws a 404 if it could NOT find it (keep it simple, just a single `app.resolver.ts` and `app.service.ts` would suffice).

Also introduce GitHub Actions where we build and keep the version in sync with the docker tag pushed to AWS ECR. For that we need to utilize `@sematic-release`.

## Fullstack -- Dockerized NestJS + Dockerized ReactJS

Then next create another branch called `dockerized-nestjs-reactjs` where we provision 2 EC2 instances for backend and frontend. So first in GitHub Action we need to build the images and tag them and upload them to AWS ECR. Next another GitHub Action must deploy them. Our NestJS app for now just need a single `GET /users/{id}` API which returns a single dummy user (do NOT care about ID, just return something with the same ID you were given) and `GET /users` to return a list of dummy users (cap it to 10 user) which will be presented in the UI (so UI's index page should show the list of users in a nice table and the when we click on a row it redirects us to a single page showing user info to us). Make sure to document everything in the `.gihub/docs` and that I can open the Swagger UI and the React app using the IP address of the EC2 instances.

Terraform outputs the backend EC2 public IP, GitHub Actions injects it as a build-time env var (`VITE_API_URL`) when building the frontend image. Attach an Elastic IP attached to backend EC2 so redeploys don't break the frontend.

Swagger UI at `http://<backend-ip>/api/docs`. React app at `http://<frontend-ip>/`.

## Dockerized FastAPI -- Python

Create a new branch called `dockerized-rest-api-in-python` where we have a GitHub Action again to build and deploy the app. We should also use `@semantic-release` while maintaining the docker image tag with what we would have inside the `pyporject.toml` file. Use Uv and `Makefile`. use the `Makefile` inside the Docker image too for bootstrapping the app (Dockerfile's CMD calls `make start`). Have just these 3 targets in the `Makefile`: `init` for initializing the project locally (create `.env` file, installing deps, etc), `start` which starts the app in prod, and `dev` which starts the app in dev env (my local machine). Also utilize docker compose file and config as a service (use pydantic-settings).

Configure a simple Swagger UI so I can play with it and open it in the browser.

`.env` is for local dev only and is gitignored. In production (EC2), config comes from instance metadata / IAM / Terraform-provisioned SSM Parameter Store values.

## Simple LLM-Powered App

Create a new branch called `simple-llm-powered-app` which needs a AWS SageMaker where we must setup a meta-llama/Llama-3.2-1B. Then create a simple Python app with PydanticAI where I can ask it to explain a simple word for me in a context. No need to think too much, just do what I did here: `https://github.com/kasir-barati/smart-novel-beatrice/tree/1b420bdf74e32b702b6b4dd4a2f959186f4323c3/src/modules/explain_word`

Use GraphQL + Strawberry, exactly like what we have in `smart-novel-beatrice`!

Also do NOT change the project structure and dependencies, just use them as they are defined there. But you should NOT bring everything since I wanna have that single mutation + a single `healthcheck` query which returns a hard coded value of `{ status: "running" }`. So here I am trying two things:

1. We need to build & publish the image. Then deploy it to the cloud. I guess since we have Terraform state stored in AWS S3 we do NOT need to worry about redeploying same SageMaker again and again. But we must redeploy our python app whenever we release a new version.
2. Setup and configure SageMaker with the model I told you.

The EC2 instance running the Python app should use its Instance Profile (IAM role) — the SageMaker SDK auto-discovers credentials from IMDS. Terraform just needs to attach an IAM policy allowing sagemaker:InvokeEndpoint on that role. The Python app only needs to know the endpoint name, which is a Terraform output injected as an env var at deploy time (not a secret). The Python app on EC2 gets AWS permissions from its Instance Profile. Terraform outputs the SageMaker endpoint name; the deploy workflow injects it as SAGEMAKER_ENDPOINT_NAME env var into the container. No API keys, no manual secrets.

Assume I have already accepted the Meta Llama 3.2 license on Hugging Face and have access to the model repository. And we have a `HF_TOKEN` in GitHub Secrets available. Do not require any additional manual AWS console configuration.

LLM abstraction: mirror the provider pattern from `src/modules/synthesize/providers/{base.py,registry.py,openai_compat.py`. Create `src/modules/explain_word/providers/{base.py, registry.py, sagemaker.py}`. The SageMaker provider uses boto3 sagemaker-runtime:InvokeEndpoint directly (do NOT use the OpenAI SDK — SageMaker endpoints require SigV4, not bearer tokens). The SageMaker provider must be exposed to PydanticAI via a custom Model subclass (see PydanticAI docs on custom models). The Agent uses this custom model.

Terraform writes the endpoint name into SSM Parameter Store (/simple-llm-app/sagemaker-endpoint-name). The deploy workflow reads it via aws ssm get-parameter and injects it as SAGEMAKER_ENDPOINT_NAME env var on docker run. This keeps the app code simple (use config as service patter -- pydantic-settings).

Use SageMaker JumpStart model meta-textgeneration-llama-3-2-1b-instruct. The Terraform resource is aws_sagemaker_model + aws_sagemaker_endpoint_config + aws_sagemaker_endpoint, pointing at the JumpStart-provided image + model artifacts. HF_TOKEN passed as env var into the container via aws_sagemaker_model.primary_container.environment.

Use SageMaker Serverless Inference (aws_sagemaker_endpoint_config with serverless_config block, 6144 MB memory, max concurrency 1). Cold start is slow (~30s) but cost is near-zero when idle. Document this trade-off. Not all JumpStart images support serverless. If they don't, fall back to ml.g5.xlarge real-time — and the LLM must say so with a cost warning.
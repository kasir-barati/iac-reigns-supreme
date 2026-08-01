variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "name_prefix" {
  description = "Prefix used for names/tags."
  type        = string
  default     = "simple-llm-powered-app"
}

variable "instance_type" {
  description = "EC2 instance type for the Python app."
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Container port that the app listens on."
  type        = number
  default     = 8000
}

# ---------------------------------------------------------------------------
# SageMaker configuration.
# ---------------------------------------------------------------------------
variable "jumpstart_model_id" {
  description = "SageMaker JumpStart model identifier for Llama 3.2 1B Instruct."
  type        = string
  default     = "meta-textgeneration-llama-3-2-1b-instruct"
}

variable "jumpstart_model_version" {
  description = "JumpStart model version (2.x tracks Llama 3.2)."
  type        = string
  default     = "2.0.0"
}

variable "jumpstart_image_uri" {
  description = <<-EOT
    Full ECR URI of the SageMaker JumpStart container image that serves the
    model. AWS publishes region-specific ECR URIs for each JumpStart model.

    Default is the HuggingFace TGI 2.3.1 image for Llama in eu-central-1.
    Update this if AWS ships a newer image, or set it via TF_VAR.
  EOT
  type        = string
  default     = "763104351884.dkr.ecr.eu-central-1.amazonaws.com/huggingface-pytorch-tgi-inference:2.3.1-tgi2.3.1-gpu-py311-cu124-ubuntu22.04"
}

variable "jumpstart_model_data_url" {
  description = <<-EOT
    S3 URI of the JumpStart-hosted model artifacts (Llama-3.2-1B-Instruct).

    Default is the eu-central-1 mirror. AWS occasionally rev the S3 URIs
    when they publish updates; set this via TF_VAR to override.
  EOT
  type        = string
  default     = "s3://jumpstart-cache-prod-eu-central-1/meta-textgeneration/meta-textgeneration-llama-3-2-1b-instruct/artifacts/inference-prepack/v2.0.0/"
}

variable "hf_token" {
  description = <<-EOT
    HuggingFace access token with read access to `meta-llama/Llama-3.2-1B-Instruct`.
    Passed as HUGGING_FACE_HUB_TOKEN into the SageMaker inference container.
    Set via TF_VAR_hf_token (CI reads it from the HF_TOKEN GitHub secret).
  EOT
  type        = string
  sensitive   = true
  default     = ""
}

variable "use_serverless_inference" {
  description = <<-EOT
    When true, deploy the endpoint as SageMaker Serverless Inference (pay per
    request, ~zero cost when idle, ~30 s cold start).

    Not every JumpStart container supports serverless. If the endpoint
    fails to reach InService, flip this to false and Terraform will provision
    a real-time endpoint on ml.g5.xlarge instead. See .github/docs/04-cost.md.
  EOT
  type        = bool
  default     = true
}

variable "realtime_instance_type" {
  description = "Instance type used when use_serverless_inference = false. GPU is required for Llama."
  type        = string
  default     = "ml.g5.xlarge"
}

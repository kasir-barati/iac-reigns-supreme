# ---------------------------------------------------------------------------
# Execution role assumed by the SageMaker endpoint container.
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "sagemaker_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "sagemaker_exec" {
  name               = "${var.name_prefix}-sagemaker-exec"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume.json
}

resource "aws_iam_role_policy_attachment" "sagemaker_full" {
  role       = aws_iam_role.sagemaker_exec.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

# ---------------------------------------------------------------------------
# The model — JumpStart-hosted Llama-3.2-1B-Instruct served by HF TGI.
# ---------------------------------------------------------------------------
resource "aws_sagemaker_model" "llama" {
  name               = "${var.name_prefix}-llama-3-2-1b-instruct"
  execution_role_arn = aws_iam_role.sagemaker_exec.arn

  primary_container {
    image          = var.jumpstart_image_uri
    model_data_url = var.jumpstart_model_data_url
    mode           = "SingleModel"

    environment = merge(
      {
        # TGI knobs — Llama 3.2 1B fits comfortably in 6 GB.
        HF_MODEL_ID      = "meta-llama/Llama-3.2-1B-Instruct"
        HF_TASK          = "text-generation"
        MAX_INPUT_LENGTH = "2048"
        MAX_TOTAL_TOKENS = "4096"
        SM_NUM_GPUS      = "1"
        # JumpStart eula acceptance for Llama models.
        ACCEPT_EULA = "true"
      },
      var.hf_token == "" ? {} : { HUGGING_FACE_HUB_TOKEN = var.hf_token },
    )
  }

  # Depend on nothing else — the model is a static reference.
}

# ---------------------------------------------------------------------------
# Endpoint configuration.
# Two mutually exclusive paths, driven by var.use_serverless_inference.
# ---------------------------------------------------------------------------
resource "aws_sagemaker_endpoint_configuration" "serverless" {
  count = var.use_serverless_inference ? 1 : 0
  name  = "${var.name_prefix}-serverless"

  production_variants {
    variant_name = "default"
    model_name   = aws_sagemaker_model.llama.name

    serverless_config {
      memory_size_in_mb = 6144
      max_concurrency   = 1
    }
  }
}

resource "aws_sagemaker_endpoint_configuration" "realtime" {
  count = var.use_serverless_inference ? 0 : 1
  name  = "${var.name_prefix}-realtime"

  production_variants {
    variant_name           = "default"
    model_name             = aws_sagemaker_model.llama.name
    initial_instance_count = 1
    instance_type          = var.realtime_instance_type
  }
}

resource "aws_sagemaker_endpoint" "llama" {
  name = "${var.name_prefix}-llama"

  endpoint_config_name = (
    var.use_serverless_inference
    ? aws_sagemaker_endpoint_configuration.serverless[0].name
    : aws_sagemaker_endpoint_configuration.realtime[0].name
  )
}
